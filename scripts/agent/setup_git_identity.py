"""Configure an explicitly authorized identity in the current Git repository."""
import os
import subprocess
import sys


def git(*args):
    return subprocess.check_output(['git', *args], text=True).strip()


def main():
    name = os.environ.get('PROJECT_GIT_AUTHOR_NAME', '').strip()
    email = os.environ.get('PROJECT_GIT_AUTHOR_EMAIL', '').strip()
    if not name or not email or '@' not in email or any(c in name + email for c in '\r\n<>'):
        sys.exit('Set valid PROJECT_GIT_AUTHOR_NAME and PROJECT_GIT_AUTHOR_EMAIL first.')
    git('rev-parse', '--show-toplevel')
    for role in ('user', 'author', 'committer'):
        git('config', '--local', f'{role}.name', name)
        git('config', '--local', f'{role}.email', email)
    git('config', '--local', 'user.useConfigOnly', 'true')
    for role in ('AUTHOR', 'COMMITTER'):
        ident = git('var', f'GIT_{role}_IDENT')
        if not ident.startswith(f'{name} <{email}> '):
            sys.exit(f'{role} identity mismatch; inspect environment overrides. No commit created.')
    print('Repository-local identity configured and effective identities verified.')


if __name__ == '__main__':
    main()
