import json
import logging
import os

import boto3
from botocore.exceptions import ClientError

logger = logging.getLogger()
logger.setLevel(os.environ.get("LOG_LEVEL", "INFO"))

_secrets_client = boto3.client("secretsmanager")
_secrets_cache: dict = {}


def get_secret(secret_arn: str) -> dict:
    """Fetch and cache a secret from Secrets Manager. Returns parsed JSON."""
    if secret_arn not in _secrets_cache:
        response = _secrets_client.get_secret_value(SecretId=secret_arn)
        _secrets_cache[secret_arn] = json.loads(response["SecretString"])
    return _secrets_cache[secret_arn]


def handler(event, context):
    environment = os.environ["ENVIRONMENT"]
    oracle_secret_arn   = os.environ["ORACLE_DB_SECRET_ARN"]
    postgres_secret_arn = os.environ["POSTGRES_DB_SECRET_ARN"]

    try:
        oracle_creds   = get_secret(oracle_secret_arn)
        postgres_creds = get_secret(postgres_secret_arn)
    except ClientError as exc:
        logger.error(json.dumps({"message": "Failed to load secret", "error": str(exc)}))
        raise

    logger.info(json.dumps({
        "message": "Scheduler triggered",
        "environment": environment,
        "api_endpoint": os.environ.get("API_ENDPOINT"),
        "secrets_loaded": ["oracle", "postgres"],
    }))

    # TODO: use oracle_creds["username"], oracle_creds["password"], etc.
    # TODO: use postgres_creds["username"], postgres_creds["password"], etc.

    return {"statusCode": 200, "body": json.dumps({"environment": environment})}
