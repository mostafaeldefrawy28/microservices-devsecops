import os
from pathlib import Path
import subprocess
import sys

import pytest


@pytest.mark.parametrize('database_url, expected_password', [
    (None, 'example@:/?#%+'),
    ('postgresql://postgres:explicit@localhost:5432/appdb', 'explicit'),
])
def test_database_password_and_url_precedence(database_url, expected_password):
    """Use raw Secret passwords and prioritize DATABASE_URL."""
    env = os.environ.copy()
    env.update({
        'DATABASE_USER': 'postgres',
        'DATABASE_PASSWORD': 'example@:/?#%+',
        'DATABASE_HOST': 'localhost',
        'DATABASE_PORT': '5432',
        'DATABASE_NAME': 'appdb',
    })
    if database_url is None:
        env.pop('DATABASE_URL', None)
    else:
        env['DATABASE_URL'] = database_url

    subprocess.run([
        sys.executable, '-c',
        'from app import app, db\n'
        'with app.app_context():\n'
        '    url = db.engine.url\n'
        '    assert url.drivername == "postgresql+psycopg2"\n'
        '    assert url.username == "postgres"\n'
        '    assert url.host == "localhost"\n'
        '    assert url.port == 5432\n'
        '    assert url.database == "appdb"\n'
        '    assert url.password == ' + repr(expected_password),
    ], cwd=Path(__file__).resolve().parents[1], env=env, check=True)
