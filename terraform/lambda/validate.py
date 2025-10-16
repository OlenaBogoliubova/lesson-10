import json
import time

def lambda_handler(event, context):
    print("Validating data...", event)
    
    time.sleep(1)
    valid = True
    details = {"rows": 100, "issues": 0}
    result = {"status": "validated" if valid else "failed", "details": details}
    return {
        'statusCode': 200,
        'body': json.dumps(result)
    }
