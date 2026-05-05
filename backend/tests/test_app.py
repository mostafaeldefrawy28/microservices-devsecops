import os
import sys

sys.path.insert(  # noqa: E402
    0,
    os.path.abspath(os.path.join(os.path.dirname(__file__), '../'))
)

import pytest  # noqa: E402
from app import app, db  # noqa: E402


@pytest.fixture
def client():
    # Setup test environment
    app.config['TESTING'] = True
    # Use in-memory SQLite for isolated testing
    app.config['SQLALCHEMY_DATABASE_URI'] = 'sqlite:///:memory:'
    with app.test_client() as client:
        with app.app_context():
            db.create_all()
        yield client


def test_health_endpoint(client):
    """Test the health check endpoint returns 200 and healthy status"""
    response = client.get('/health')
    assert response.status_code == 200
    data = response.get_json()
    assert data['status'] == 'healthy'
    assert 'database' in data


def test_get_tasks_empty(client):
    """Test that the tasks list is returned correctly as a list"""
    response = client.get('/api/tasks')
    assert response.status_code == 200
    assert isinstance(response.get_json(), list)
