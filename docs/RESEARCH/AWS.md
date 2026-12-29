# Infrastructure as Code
Source: [Red Hat](https://www.redhat.com/en/topics/automation/what-is-infrastructure-as-code-iac)

Basically, IaC is the practice of managing and provisioning IT infra using machine-readable config files and automation instead of manual clicks in a console.

This allows for spinning up identical environments, on-demand test stacks, and avoid undocumented, ad-hoc configuration changes.
# AWS Lambda
Sources: 
[AWS Lambda Introduction - What is it and Why is it Useful?](https://www.youtube.com/watch?v=UsaiOEFdfs0)

History:
- (Early 2000s) Traditional Company Specific Data Centers
- (Mid to Late 2000s) Early Cloud Infrastructure (EC2): start renting amazon's servers instead
- (2014) Enhanced Cloud Infrastructure: pay for execution
    - Pay per use

What is AWS Lambda?
- Compute Service
- Run code at scale without worrying about servers
- You write Functions -> primary unit of Lambda
    - create, update, deploy functions
- Useful in API Hosting, Event Processing, Ad-hoc or timer based jobs

Workflow
- Create a function (infra as code, cli, etc.)
- Write and upload your code
- Run your function

Example Python handler for an API Gateway HTTP API event:
```python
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
            "body": json.dumps({"error": "Invalid request"}),
        }

    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps({
            "text": request.text,
            "items": [],
            "status": "success",
        }),
    }
```

What happens:
- Triggers: Something else in AWS (like an API Gateway receiving an HTTP request, a file landing in an S3 bucket, or a scheduled timer) sends an event to the AWS Lambda service.
- Spin-up: AWS catches that event, quickly spins up a lightweight micro-VM (Firecracker), loads your code, and passes the event data into your function as a simple JSON object.

Pros and Cons:
- No Servers to Manage
- Autoscaling - support very high levels of throughput
    - seen 4000 transactions per second
    - Does abstraction for you
- Pay per use
- Fast performance, can tune lambda (add more provision memory)
    - Graviton based instance: new CPU type with 20-30% reduced costs
- Service integrations
    - DynamoDB, S3, SNS
- Easy to use bc less moving parts
- Gain flexibility, lose control

# AWS API Gateway
AWS service for creating, publishing, maintaining, monitoring, and securing REST, HTTP, and WebSocket APIs at any
scale. 

It will be handling incoming HTTP/WebSocket requests, manages routing, enforces security/authentication, and throttles traffic. For this project, it will translate those requests into events that trigger AWS Lambda functions. 

Flow: 
```mermaid
flowchart TD
A["`**Client Request** 
*to a public API Gateway endpoint*`"] --> B["`**Gateway Processing**
*API Gateway validates, authenticates/authorizes, enforces rate limits, and routes request to backend integration*`"]
B --> C["`**Lambda Invocation**
*packages HTTP details into JSON event payload and invokes Lambda function*`"]
C --> D["`**Lambda Execution** 
*spins up execution environment, runs business logic, and returns response.*`"]

```

For example, a client can send JSON to the API's `POST /v1/interpret` route:
```bash
curl -X POST "$API_URL/v1/interpret" \
  -H "Content-Type: application/json" \
  -d '{"text":"Pick up groceries"}'
```

The Lambda proxy response has an HTTP status code and a JSON-encoded body:
```json
{
  "statusCode": 200,
  "body": "{\"text\":\"Pick up groceries\",\"items\":[],\"status\":\"success\"}"
}
```

# AWS Cognito
Helps implement secure sign-in and access control for users, AI agents, and microservices.

# AWS SAM
Open source framework for building, testing, and deploying serverless applications on AWS using shorthand Infrastructure as Code (IaC) templates and a CLI.

Example SAM template wiring an HTTP API route to a Python Lambda function:
```yaml
AWSTemplateFormatVersion: '2010-09-09'
Transform: AWS::Serverless-2016-10-31

Globals:
  Function:
    Runtime: python3.12
    Timeout: 25
    MemorySize: 256

Resources:
  JotApi:
    Type: AWS::Serverless::HttpApi
    Properties:
      StageName: dev

  InterpretFunction:
    Type: AWS::Serverless::Function
    Properties:
      CodeUri: src/
      Handler: app.lambda_handler
      Architectures:
        - arm64
      Events:
        Interpret:
          Type: HttpApi
          Properties:
            ApiId: !Ref JotApi
            Path: /v1/interpret
            Method: POST
```

Build and deploy the application with the SAM CLI:
```bash
sam build
sam deploy --guided
```

# Amazon Bedrock
Helps you build generative AI apps and agents using foundational models from multiple providers through a single API.

# Amazon Cloudwatch
Monitoring and observability service for collecting metrics, logs, traces, and profiles across AWS, on-premises senvironments, and other clouds like Azure and GCP.
