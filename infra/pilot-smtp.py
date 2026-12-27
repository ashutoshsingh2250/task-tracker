#!/usr/bin/env python3
"""Verify a relay without sending mail, then configure the pilot containers."""
import getpass
import json
import os
from pathlib import Path
import re
import subprocess
import sys


def main():
    if os.geteuid() or not sys.stdin.isatty():
        sys.exit('Run as root from an interactive terminal.')
    os.umask(0o077)
    os.chdir('/opt/task-tracker')
    config = Path('/etc/task-tracker')
    env = config / 'prod.env'
    os.environ['COMPOSE_ENV_FILES'] = str(env)
    os.environ['COMPOSE_FILE'] = 'infra/docker-compose.prod.yml:infra/docker-compose.pilot.yml'
    host = input('SMTP server hostname: ').strip()
    port = input('SMTP port (usually 587 or 465): ').strip()
    sender = input('Verified sender email: ').strip()
    if not (re.fullmatch(r'[a-zA-Z0-9.-]+', host) and re.fullmatch(r'[0-9]{1,5}', port)
            and 0 < int(port) <= 65535 and re.fullmatch(r'[a-zA-Z0-9._+%-]+@[a-zA-Z0-9.-]+', sender)):
        sys.exit('Check the hostname, port and sender address.')
    user = getpass.getpass('SMTP username (hidden): ').strip()
    password = getpass.getpass('SMTP password or app password (hidden): ').strip()
    if not user or not password:
        sys.exit('Both credentials are required.')
    options = dict(host=host, port=int(port), secure=int(port) == 465, requireTLS=int(port) != 465,
                   connectionTimeout=15000, greetingTimeout=15000, socketTimeout=20000,
                   auth=dict(user=user, **{'pass': password}))
    verify = """
      const smtp = require('nodemailer').createTransport(JSON.parse(require('fs').readFileSync(0,'utf8')));
      smtp.verify().then(() => process.exit(0), () => process.exit(1));
    """
    command = ['docker', 'compose']
    probe = subprocess.run(command + ['exec', '-T', 'backend', 'node', '-e', verify],
                           input=json.dumps(options), text=True, timeout=60, capture_output=True)
    if probe.returncode:
        sys.exit('SMTP verification failed. No settings changed. Check the address, TLS port and credentials.')
    for name, value in [('smtp-user', user), ('smtp-pass', password)]:
        path = config / 'app' / name
        staged = path.with_suffix('.new')
        staged.write_text(value)
        os.chown(staged, 1000, 1000)
        staged.chmod(0o400)
        staged.replace(path)
    updated = dict(SMTP_HOST=host, SMTP_PORT=port, SMTP_FROM=sender, VAPID_SUBJECT='mailto:' + sender)
    lines = [line for line in env.read_text().splitlines() if line.partition('=')[0] not in updated]
    staged = env.with_suffix('.new')
    staged.write_text('\n'.join(lines + [f'{k}={v}' for k, v in updated.items()]) + '\n')
    staged.replace(env)
    subprocess.run(command + ['up', '-d', '--no-deps', '--force-recreate', '--wait', '--wait-timeout', '120',
                              'backend', 'worker'], check=True)
    (config / 'wait-smtp.yml').unlink(missing_ok=True)
    print('SMTP verified. API and worker are ready. No email was sent.')


if __name__ == '__main__':
    main()
