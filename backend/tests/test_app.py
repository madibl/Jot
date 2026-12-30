import json

import pytest

from src.app import lambda_handler


def test_interpret_returns_submitted_text():
    event = {"body": json.dumps({"text": "Buy apples"})}

    response = lambda_handler(event, None)

    assert response["statusCode"] == 200
    assert response["headers"]["Content-Type"] == "application/json"
    assert json.loads(response["body"]) == {
        "text": "Buy apples",
        "items": [],
        "status": "success",
    }


@pytest.mark.parametrize(
    "event",
    [
        {},
        {"body": '{"wrong_field":"Buy apples"}'},
        {"body": '{"text":42}'},
        {"body": "invalid JSON"},
    ],
    ids=["missing-body", "missing-text", "wrong-type", "malformed-json"],
)
def test_interpret_rejects_invalid_requests(event):
    response = lambda_handler(event, None)

    assert response["statusCode"] == 400
    assert json.loads(response["body"]) == {"error": "Invalid request"}
