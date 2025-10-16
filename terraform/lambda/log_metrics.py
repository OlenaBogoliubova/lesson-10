import json
import time

def lambda_handler(event, context):
    print("Logging metrics...", event)
    
    time.sleep(1)
    metrics = {"accuracy": 0.85, "loss": 0.15}
    return {
        'statusCode': 200,
        'body': json.dumps({"status": "logged", "metrics": metrics})
    }
