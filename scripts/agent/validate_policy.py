"""Structural and optional outgoing commit checks; not a functional test suite."""
import argparse
import os
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
POLICIES = ('engineering', 'testing', 'security', 'ui-ux', 'assets', 'data', 'performance', 'release')
PROMPTS = ('universal', 'initialize', 'implement', 'resume', 'incremental-change', 'bug-fix', 'review', 'finalize')


def git(*args):
    return subprocess.check_output(['git', '-C', str(ROOT), *args], text=True).strip()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--base', help='Explicit outgoing commit comparison base (e.g. origin/main)')
    args = parser.parse_args()
    errors = []
    required = ['AGENTS.md', 'CLAUDE.md', 'README.md', '.claude/settings.json']
    required += [f'.agent/policies/{p}.md' for p in POLICIES]
    required += [f'.agent/prompts/{p}.md' for p in PROMPTS]
    for item in required:
        if not (ROOT / item).is_file():
            errors.append(f'Missing {item}')
    for taskfile in sorted((ROOT / 'specs').glob('**/tasks.md')):
        seen = set()
        for line in taskfile.read_text(encoding='utf-8').splitlines():
            match = re.match(r'^\s*-\s+\[[ xX]\]\s+(T\d+)\b', line)
            if match:
                task_id = match.group(1)
                if task_id in seen:
                    errors.append(f'{taskfile.relative_to(ROOT)}: duplicate {task_id}')
                seen.add(task_id)
            elif re.match(r'^\s*-\s+\[.*?\]\s+T\d+\b', line):
                errors.append(f'{taskfile.relative_to(ROOT)}: malformed task checkbox: {line}')
    if args.base:
        name = os.environ.get('PROJECT_GIT_AUTHOR_NAME', '').strip()
        email = os.environ.get('PROJECT_GIT_AUTHOR_EMAIL', '').strip()
        if not name or not email:
            errors.append('Set both authorized identity environment variables for commit validation.')
        else:
            try:
                base = git('rev-parse', '--verify', '--end-of-options', args.base + '^{commit}')
                for commit in git('rev-list', f'{base}..HEAD').splitlines():
                    fields = git('show', '-s', '--format=%an%x00%ae%x00%cn%x00%ce', commit).split('\x00')
                    if fields != [name, email, name, email]:
                        errors.append(f'{commit[:12]}: author/committer identity mismatch')
                    message = git('show', '-s', '--format=%B', commit)
                    for line in message.splitlines():
                        if re.match(r'\s*co-authored-by:', line, re.I) and re.search(r'claude|anthropic|codex|openai|copilot|chatgpt|\[bot\]', line, re.I):
                            errors.append(f'{commit[:12]}: possible AI co-author trailer; review required')
            except subprocess.CalledProcessError:
                errors.append('Git comparison failed; check repository and explicit base ref.')
    if errors:
        print('\n'.join(errors), file=sys.stderr)
        return 1
    print('Applicable structural checks passed.' + (' Outgoing commits checked.' if args.base else ' Commit validation not requested.'))
    return 0


if __name__ == '__main__':
    sys.exit(main())
