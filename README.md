#  Terraform AWS Infrastructure — EC2 & S3 (Beginner Project)

A hands-on Infrastructure as Code (IaC) project that uses **Terraform** to provision an **AWS EC2 instance** and an **AWS S3 bucket**, fully automated from a single configuration. This repository documents the entire journey — from installing Terraform to destroying the infrastructure — with screenshots, command explanations, and interview prep.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.0-844FBA?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900?logo=amazonaws&logoColor=white)
![Provider](https://img.shields.io/badge/AWS%20Provider-~%3E6.0-blue)
![License](https://img.shields.io/badge/License-MIT-green)

---

## Project Overview

This project demonstrates the **complete Terraform lifecycle** on AWS:

- Writing provider and resource configuration in HCL (`.tf` files)
- Initializing a working directory (`terraform init`)
- Validating and formatting code (`terraform validate`, `terraform fmt`)
- Previewing and applying changes (`terraform plan`, `terraform apply`)
- Provisioning a **t2.micro EC2 instance** and an **S3 bucket** in AWS (`ap-south-1` region)
- Tearing everything down cleanly (`terraform destroy`)

The goal isn't just "run some commands" — it's to understand **what each file does, what each command generates, and why**, so this repo doubles as a **study guide** as well as a working project.

---

##  Architecture

```text
                ┌─────────────────────────────┐
                │        Terraform CLI         │
                │  (init / plan / apply / etc) │
                └───────────────┬──────────────┘
                                │
                                ▼
                ┌─────────────────────────────┐
                │      AWS Provider Plugin     │
                │   (terraform-provider-aws)   │
                └───────────────┬──────────────┘
                                │  Authenticated using
                                │  AWS CLI credentials
                                ▼
                ┌─────────────────────────────┐
                │           AWS Cloud          │
                │        Region: ap-south-1    │
                └───────────────┬──────────────┘
                    ┌───────────┴───────────┐
                    ▼                       ▼
        ┌───────────────────────┐  ┌───────────────────────┐
        │   EC2 Instance         │  │   S3 Bucket           │
        │   Terraform-Server     │  │ dushyant-terraform-   │
        │   t2.micro              │  │ nomad-2026            │
        └───────────────────────┘  └───────────────────────┘
```

---

##  Prerequisites

| Requirement | Purpose |
|---|---|
| AWS Account | To provision real cloud resources |
| Terraform CLI | To write and execute IaC |
| AWS CLI | To authenticate Terraform against AWS |
| IAM User with programmatic access | Least-privilege credentials for Terraform |
| Text editor (VS Code recommended) | Writing `.tf` files |

---

## Step 1 — Install Terraform

### Windows
1. Download the Terraform binary (`.zip`) from the [official Terraform downloads page](https://developer.hashicorp.com/terraform/install).
2. Extract it — you'll get a single file: `terraform.exe`.
3. Place it in a permanent folder, e.g. `C:\terraform\`.

### macOS (Homebrew)
```bash
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
```

### Linux (Ubuntu/Debian)
```bash
sudo apt update && sudo apt install -y gnupg software-properties-common
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform
```

### Verify installation
```bash
terraform -version
```

---

## Step 2 — Add Terraform to PATH

If you downloaded the raw binary (Windows especially), Terraform won't be recognized in the terminal until it's on your system `PATH`.

**Windows:**
1. Search **"Environment Variables"** in the Start menu → **Edit the system environment variables**.
2. Click **Environment Variables** → under **System variables**, select `Path` → **Edit**.
3. Click **New** → add the folder where `terraform.exe` lives, e.g. `C:\terraform\`.
4. Click **OK** on all dialogs, then **restart your terminal**.
5. Confirm with:
   ```bash
   terraform -version
   ```

**macOS/Linux:** Homebrew and `apt` installs already place Terraform on the `PATH` automatically.

---

## Step 3 — Install AWS CLI

### Windows
Download and run the [AWS CLI MSI installer](https://awscli.amazonaws.com/AWSCLIV2.msi).

### macOS
```bash
curl "https://awscli.amazonaws.com/AWSCLIV2.pkg" -o "AWSCLIV2.pkg"
sudo installer -pkg AWSCLIV2.pkg -target /
```

### Linux
```bash
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
```

### Verify installation
```bash
aws --version
```

---

## Step 4 — Create an IAM User

Never use your AWS **root account** credentials for Terraform. Instead, create a dedicated IAM user.

1. Log in to the [AWS Management Console](https://console.aws.amazon.com/) → go to **IAM**.
2. In the left sidebar, select **Users** → **Create user**.
3. Enter a username, e.g. `terraform-admin`.
4. Choose **"Attach policies directly"**.
5. For learning/demo purposes, attach:
   - `AmazonEC2FullAccess`
   - `AmazonS3FullAccess`

   > ⚠️ For production, replace these broad policies with a **custom least-privilege policy** scoped only to the actions Terraform actually needs.
6. Click **Create user**.

---

## Step 5 — Generate Access Key & Secret Key

1. Open the newly created IAM user → go to the **Security credentials** tab.
2. Under **Access keys**, click **Create access key**.
3. Select use case: **Command Line Interface (CLI)**.
4. Acknowledge the recommendation prompt → **Create access key**.
5. **Download the `.csv` file** or copy both values immediately:
   - `Access Key ID`
   - `Secret Access Key`

> 🔒 **Security Warning:** The Secret Access Key is shown **only once**. Never commit it to GitHub, never hardcode it in `.tf` files, and store it securely (password manager / AWS Secrets Manager).

---

## Step 6 — Configure AWS CLI

Run:
```bash
aws configure
```

You'll be prompted for:
```text
AWS Access Key ID [None]: <your-access-key-id>
AWS Secret Access Key [None]: <your-secret-access-key>
Default region name [None]: ap-south-1
Default output format [None]: json
```

This writes your credentials to:
- `~/.aws/credentials` (the keys)
- `~/.aws/config` (region & output format)

Terraform's AWS provider automatically picks up credentials from these files — **no need to hardcode them anywhere in your `.tf` files.**

---

## Step 7 — Verify AWS Connection

```bash
aws sts get-caller-identity
```

Expected output confirms your identity:
```json
{
    "UserId": "AIDAxxxxxxxxxxxxxxxxx",
    "Account": "123456789012",
    "Arn": "arn:aws:iam::123456789012:user/terraform-admin"
}
```

If this returns valid data, Terraform is ready to authenticate against your AWS account.

---

##  Project Structure

**Local working directory** (what you see on your machine after `apply` — matches `Screenshot/Project Directory.png`):
```text
TERRAFORM_PROJECT/
├── .terraform/               ← provider plugins/modules
├── .terraform.lock.hcl       ← provider lock file
├── provider.tf                ← provider configuration
├── main.tf                    ← infrastructure configuration
├── terraform.tfstate          ← state file
└── terraform.tfstate.backup   ← backup of previous state
```

**GitHub repo** (what actually gets pushed — `.terraform/` and state files excluded via `.gitignore`):
```text
terraform-aws-getting-started/
│
├── README.md                    ← This file
├── provider.tf                  ← AWS provider & version configuration
├── main.tf                      ← EC2 + S3 resource definitions
├── .gitignore                   ← Excludes state/secret files from Git
│
└── Screenshot/
    ├── Project Directory.png
    ├── provider.png
    ├── main.png
    ├── terraform init.png
    ├── terraform validate and terraform fmt.png
    ├── terraform apply.png
    ├── EC2_Created.png
    ├── S3-Bucket_Created.png
    └── terraform destory.png
```

>  **Never commit** `.terraform/`, `terraform.tfstate`, or `terraform.tfstate.backup` to GitHub — they may contain sensitive data and are environment-specific. See [`.gitignore`](#understanding-terraform-generated-files) below.

---

##  Terraform Authentication Flow

```text
aws configure → writes ~/.aws/credentials
        │
terraform apply → AWS provider → AWS SDK reads credentials
        │
Signs request → sends to AWS API → IAM checks permissions
        │

## Skills Demonstrated

Infrastructure as Code (IaC) · Terraform fundamentals · AWS provider configuration · EC2 provisioning · S3 bucket creation · AWS CLI & IAM authentication · Terraform state management · Terraform workflow & lifecycle · Troubleshooting · Technical documentation

---

## Cleanup

To avoid ongoing AWS charges, always destroy resources once you're done experimenting:

```bash
terraform destroy
```

Type `yes` when prompted. Verify in the AWS Console that the EC2 instance is terminated and the S3 bucket is deleted.

---
