# Photo-Dex

Photo-Dex is an AWS-hosted pokedex with ability to take a photo and upload and morph into a pokemon. The goal is to "collect them all". Pray Nintendo don't sue us.

Link to the Repository: https://github.com/SWEN-614-Team-1/photo-dex

---

## How the app works
1. The web app will let you submit a photo.
2. Once the image is submitted the backend will automatically be triggered to process.
3. During the backend process, we run image recognition to convert image to extract key features and descriptions.
4. Once the key words are extracted, it is used to query a vector db(S3 vectors) to search for a semantically similar pokemon

  - (All of the data is generated/dumped into s3 using ecs fargate during provision).

5. The resulting pokemon is returned to frontend.

---

## Setup Guide (Remote AWS Deployment) (Setup Action) [RECOMMENDED]
1. Navigate to the `photo-dex` repository on GitHub
2. On the top navigation bar, click `Settings`
3. Under `Code and automation`, click `Enviroments`
4. Click on the enviroment matching your GitHub username.
5. Enter the following credentials into the existing environment secrets (The secrets are predefined with placeholder values and should be replaced with your own): 

 - AWS_ACCESS_KEY_ID
 - AWS_SECRET_ACCESS_KEY
 - OBSERVABILITY_ALARM_EMAIL (Email address that receives CloudWatch alerts
   - Default value: Already set to your provided RIT email
 - TF_VAR_EC2_KEY_NAME
 - TF_STATE_KEY
   - Default value: `state/{GitHub username}/terraform.tfstate`
 
6. Once each secret has been set, click on `Actions` on the top navigation bar
7. On the left, click the pinned workflow, `Photo-Dex Terraform`
8. In the top right of the workflow box, click the `Run workflow` dropdown:

 - First, select your GitHub username under `Target user enviroment`
 - In order to deploy the AWS resources, select `terraform_apply` under `Terraform Action to Perform`
 - Optionally, disable `Route 53 custom frontend domain` by selecting `disabled`
 - Finally, click `Run workflow` at the bottom of the dialog
 
9. GitHub Actions will deploy the resources to your AWS account. Once finished, the `frontend_url` can be used to access the web (Note: If using the Route53 frontend domain, it can take anywhere from 1 to 5 minutes for the URL to bind)
10. Afterwards, follow the same workflow steps but with `terraform_destroy` in order to properly close out all AWS resources

## Alternative Setup (Local)
1. Install required tools

  - [node.js](https://nodejs.org/en/download)
  - [docker](https://docs.docker.com/engine/install/)
  - [terraform cli](https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli)(duh)
  - [go compiler](https://go.dev/doc/install)(optional: for development only)

2. provision an s3 bucket(this is used for shared lock and save builds like docker images)
3. fill variables: `cp terraform.example.tfvars terraform.auto.tfvars`
4. terraform plan
5. terraform apply
6. Upload frontend content

  - `./script/upload.sh`

7. Open up browser with url from `frontend_url`

## User Guide

### Getting started
1. Open the app using the frontend URL shown in the GitHub Actions summary (or `terraform output frontend_url`).
2. Click **Create account** in the top-right corner and sign up with an email and password.
3. After confirming your account, click **Login** to sign in.

### Capturing a Pokemon
1. Click **Capture** in the navigation bar.
2. Either:
   - Drag and drop an image onto the upload area, or
   - Click **Choose file** to pick one from your device, or
   - Click **Open camera** to take a photo directly in the browser.
3. Once you are happy with the preview, click **Submit image**.
4. The backend processes your photo — this takes a few seconds. You will land on a results page showing which Pokemon was matched and why.
5. Keep the result to add it to your collection, or discard it to try again.

Sample images to test with are in [`./sample-images`](./sample-images/README.md).

### Viewing your Photo-Dex
- Click **Photo-Dex** in the navigation bar to browse every Pokemon you have kept, see recent capture history, and read the match reasoning for each entry.

### Your profile
1. Click the circular profile icon in the top-right corner of the navigation bar.
2. Select **Profile** from the dropdown.
3. The profile page shows your full Pokédex collection on the left — the same view as Photo-Dex, embedded for quick access.
4. On the right panel you can see your account email and upload a profile picture (click the avatar or the camera icon that appears on hover). Profile pictures are stored locally in your browser and persist across logout/login.

## Observability Verification

Photo-Dex includes CloudWatch alarms and SNS email notifications so instructors and course assistants can verify that alerting works during project testing.

### What is monitored

Photo-Dex monitors two custom CloudWatch metrics:

| Purpose | CloudWatch Namespace | Metric Name | When It Is Emitted |
| --- | --- | --- | --- |
| Production processing alert | `PhotoDex/CaptureProcessing` | `CaptureProcessingFailureCount` | Emitted when backend image capture processing fails. |
| Instructor verification alert | `PhotoDex/CaptureDecisions` | `RejectedCaptureCount` | Emitted when a user releases/rejects a processed Pokemon result. |

The production metric, `CaptureProcessingFailureCount`, represents a realistic operational issue: a failure in the upload-processing pipeline means users may not receive Pokemon matches after submitting images.

The verification metric, `RejectedCaptureCount`, exists so the alarm can be triggered safely and repeatably through the normal application UI without intentionally breaking AWS resources.

### Alarm threshold and trigger condition

Terraform creates the following CloudWatch alarms:

| Alarm Name | Metric | Trigger Condition |
| --- | --- | --- |
| `photo-dex-capture-processing-failures` | `CaptureProcessingFailureCount` | Alarm triggers when the metric `Sum` is greater than or equal to `1` during one `300` second period. |
| `photo-dex-capture-rejection-demo-trigger` | `RejectedCaptureCount` | Alarm triggers when the metric `Sum` is greater than or equal to `1` during one `300` second period. |

Both alarms use:

- Statistic: `Sum`
- Period: `300` seconds
- Evaluation periods: `1`
- Datapoints to alarm: `1`
- Threshold: `1`
- Missing data behavior: `notBreaching`

### SNS notification delivery

Terraform creates an SNS topic named:

```text
photo-dex-capture-processing-alerts
```

## Cleanup (Teardown Action)
1. In order to clean up the AWS resources, you will need to run `terraform_destroy` from GitHub Actions.
2. Using the `Photo-Dex Terraform` workflow from the `Actions` page, click the `Run workflow` dropdown:

 - First, select your GitHub username under `Target user enviroment`
 - In order to teardown the AWS resources, select `terraform_destroy` under `Terraform Action to Perform`
 - Optionally, click `Preserve Cognito user pool and its users across destroy` to persist user credentials
 - Finally, click `Run workflow` at the bottom of the dialog

3. The workflow will run Terraform to tear down the AWS resources and shut down the application. Congrats!