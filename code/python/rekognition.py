import base64
import json
import logging

import boto3
from botocore.exceptions import ClientError


logger = logging.getLogger(__name__)
rekognition = boto3.client("rekognition")


def lambda_handler(event, context):
    try:
        body = event.get("body", event)
        if isinstance(body, str):
            body = json.loads(body)

        if "image" not in body:
            raise ValueError("Invalid source. Only base64 encoded image bytes are supported.")

        image_bytes = body["image"].encode("utf-8")
        image = {"Bytes": base64.b64decode(image_bytes)}

        rekognition_response = rekognition.detect_faces(
            Image=image,
            Attributes=["ALL"]
        )

        face_details = rekognition_response["FaceDetails"]
        if len(face_details) != 1:
            raise ValueError("Please upload a picture with only one face.")

        face = face_details[0]
        smile = face["Smile"]
        eyes_open = face["EyesOpen"]

        result = "Bad Profile Photo"
        if smile["Value"] is True and eyes_open["Value"] is True:
            result = "Good Profile Photo"

        return {
            "statusCode": 200,
            "body": json.dumps(result)
        }

    except ClientError as err:
        error_message = f"Couldn't analyze image. {err.response['Error']['Message']}"
        logger.error("Error function %s: %s", context.invoked_function_arn, error_message)

        return {
            "statusCode": 400,
            "body": json.dumps({
                "Error": err.response["Error"]["Code"],
                "ErrorMessage": error_message
            })
        }

    except ValueError as val_error:
        logger.error("Error function %s: %s", context.invoked_function_arn, val_error)

        return {
            "statusCode": 400,
            "body": json.dumps({
                "Error": "ValueError",
                "ErrorMessage": str(val_error)
            })
        }
