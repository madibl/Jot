import json

from pydantic import BaseModel, ValidationError


class InterpretRequest(BaseModel):
    text: str


def lambda_handler(event, context):
    try:
        request = InterpretRequest.model_validate_json(
            event.get("body") or "{}"
        )
    except ValidationError:
        return {
            "statusCode": 400,
            "body": json.dumps({
                "error": "Invalid request"
            })
        }

    return {
        "statusCode": 200,
        "headers": {
            "Content-Type": "application/json"
        },
        "body": json.dumps({
            "text": request.text,
            "items": [],
            "status": "success"
        })
    }