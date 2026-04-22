import json

def lambda_handler(event, context):
    """
    Lambda function handler for the /hello endpoint.
    """
    return {
        "statusCode": 200,
        "body": json.dumps({
            "message": "hello world",
        }),
    }
