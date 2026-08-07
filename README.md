# 🚀 Terraform AWS Infrastructure — EC2 & S3 (Beginner Project)

A hands-on Infrastructure as Code (IaC) project that uses **Terraform** to provision an **AWS EC2 instance** and an **AWS S3 bucket**, fully automated from a single configuration. This repository documents the entire journey — from installing Terraform to destroying the infrastructure — with screenshots, command explanations, and interview prep.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.0-844FBA?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900?logo=amazonaws&logoColor=white)
![Provider](https://img.shields.io/badge/AWS%20Provider-~%3E6.0-blue)
![License](https://img.shields.io/badge/License-MIT-green)

---

## 📑 Table of Contents

1. [Project Overview](#-project-overview)
2. [Architecture](#-architecture)
3. [Prerequisites](#-prerequisites)
4. [Step 1 — Install Terraform](#step-1--install-terraform)
5. [Step 2 — Add Terraform to PATH](#step-2--add-terraform-to-path)
6. [Step 3 — Install AWS CLI](#step-3--install-aws-cli)
7. [Step 4 — Create an IAM User](#step-4--create-an-iam-user)
8. [Step 5 — Generate Access Key & Secret Key](#step-5--generate-access-key--secret-key)
9. [Step 6 — Configure AWS CLI](#step-6--configure-aws-cli)
10. [Step 7 — Verify AWS Connection](#step-7--verify-aws-connection)
11. [Project Structure](#-project-structure)
12. [File Explanations](#-file-explanations)
13. [Terraform Workflow & Commands](#-terraform-workflow--commands)
14. [What Happens Internally](#-what-happens-internally)
15. [Terraform Authentication Flow](#-terraform-authentication-flow)
16. [Understanding Terraform-Generated Files](#-understanding-terraform-generated-files)
17. [Common Errors & Fixes](#-common-errors--fixes)
18. [Skills Demonstrated](#-skills-demonstrated)
19. [Screenshots](#-screenshots)
20. [Interview Questions](#-interview-questions)
21. [Best Practices](#-best-practices)
22. [Future Improvements](#-future-improvements)
23. [Cleanup](#-cleanup)
24. [License](#-license)

---

## 📌 Project Overview

This project demonstrates the **complete Terraform lifecycle** on AWS:

- Writing provider and resource configuration in HCL (`.tf` files)
- Initializing a working directory (`terraform init`)
- Validating and formatting code (`terraform validate`, `terraform fmt`)
- Previewing and applying changes (`terraform plan`, `terraform apply`)
- Provisioning a **t2.micro EC2 instance** and an **S3 bucket** in AWS (`ap-south-1` region)
- Tearing everything down cleanly (`terraform destroy`)

The goal isn't just "run some commands" — it's to understand **what each file does, what each command generates, and why**, so this repo doubles as a **study guide** as well as a working project.

---

## 🏗 Architecture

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

## ✅ Prerequisites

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

## 📂 Project Structure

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

> ⚠️ **Never commit** `.terraform/`, `terraform.tfstate`, or `terraform.tfstate.backup` to GitHub — they may contain sensitive data and are environment-specific. See [`.gitignore`](#understanding-terraform-generated-files) below.

---

## 📝 File Explanations

### `provider.tf`
```hcl
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}
```

| Block | Meaning |
|---|---|
| `terraform { }` | Root settings block: enforces a minimum Terraform CLI version and declares which providers this project needs. |
| `required_providers` | Tells Terraform to download the **AWS provider** from the HashiCorp registry (`hashicorp/aws`), version `~> 6.0` (any 6.x release, but not 7.0). |
| `provider "aws"` | Configures the AWS provider itself — here, it sets the default region (`ap-south-1` — Mumbai) that all AWS resources in this project will be created in. |

### `main.tf`
```hcl
resource "aws_instance" "my_server" {
  ami           = "ami-0f58b397bc5c1f2e8"
  instance_type = "t2.micro"
  tags = {
    Name = "Terraform-Server"
  }
}

resource "aws_s3_bucket" "my_bucket" {
  bucket = "dushyant-terraform-nomad-2026"
  tags = {
    Name        = "Terraform Demo Bucket"
    Environment = "Dev"
    Owner       = "Dushyant"
  }
}
```

| Block | Meaning |
|---|---|
| `resource "aws_instance" "my_server"` | Declares an EC2 instance resource. `"aws_instance"` is the resource **type**; `"my_server"` is the local **name** Terraform uses to refer to it internally. |
| `ami` | The Amazon Machine Image ID — the OS template the instance boots from (here, an Amazon Linux 2023 AMI in `ap-south-1`). AMI IDs are **region-specific**, so verify before reuse. |
| `instance_type` | The hardware size — `t2.micro` is part of the AWS Free Tier. |
| `tags` | Key-value metadata attached to the resource, useful for identification, billing, and automation. |
| `resource "aws_s3_bucket" "my_bucket"` | Declares an S3 bucket resource. |
| `bucket` | The **globally unique** S3 bucket name (must be unique across *all* AWS accounts worldwide, not just yours). |

---

## ⚙️ Terraform Workflow & Commands

The standard Terraform lifecycle, in order:

```text
terraform init  →  terraform fmt  →  terraform validate  →  terraform plan  →  terraform apply  →  terraform destroy
```

### `terraform init`
```bash
terraform init
```
- Initializes the working directory.
- Downloads the provider plugin(s) declared in `provider.tf` (here, the AWS provider) into the `.terraform/` folder.
- Creates/updates `.terraform.lock.hcl` to lock provider versions.
- **Must be run first**, and again any time providers/modules change.

### `terraform fmt`
```bash
terraform fmt
```
- Automatically rewrites `.tf` files into Terraform's canonical formatting style (consistent indentation, spacing, alignment).
- Doesn't change logic — purely cosmetic/style, but keeps code clean and consistent across a team.

### `terraform validate`
```bash
terraform validate
```
- Checks whether the configuration is **syntactically valid** and internally consistent (correct argument names, valid resource types, etc.).
- Does **not** check against AWS itself — it's a local syntax/logic check only.

### `terraform plan`
```bash
terraform plan
```
- Builds an **execution plan**: compares your `.tf` configuration against the current state and shows exactly what will be **created, changed, or destroyed** — without touching real infrastructure.
- Always good practice to run this before `apply`.

### `terraform apply`
```bash
terraform apply
```
- Executes the plan: actually creates/updates resources in AWS.
- Prompts for confirmation (type `yes`) unless run with `-auto-approve`.
- Writes the real-world resource state into `terraform.tfstate`.

### `terraform destroy`
```bash
terraform destroy
```
- Reads the current state file and **deletes every resource** Terraform is tracking.
- Also prompts for confirmation.
- Used to tear down infrastructure cleanly and avoid ongoing AWS charges.

### Other useful commands
| Command | Purpose |
|---|---|
| `terraform show` | Prints the current state in human-readable form. |
| `terraform state list` | Lists all resources currently tracked in state. |
| `terraform output` | Displays any declared output values. |
| `terraform apply -auto-approve` | Applies without an interactive confirmation prompt (useful in CI/CD). |
| `terraform destroy -auto-approve` | Destroys without confirmation prompt. |

### Command cheat sheet — talks to AWS? what does it touch?

| Command | Talks to AWS? | Creates / Updates |
|---|:---:|---|
| `terraform init` | ❌ No | `.terraform/`, `.terraform.lock.hcl` |
| `terraform fmt` | ❌ No | Rewrites `.tf` files (style only) |
| `terraform validate` | ❌ No | Nothing (local syntax check) |
| `terraform plan` | ✅ Yes | Nothing (or a `tfplan` file if `-out` used) |
| `terraform apply` | ✅ Yes | `terraform.tfstate`, `terraform.tfstate.backup` |
| `terraform show` / `state list` | ❌ Reads state only | Nothing |
| `terraform destroy` | ✅ Yes | Updates `terraform.tfstate` |

---

## 🔄 What Happens Internally

**`terraform init`**
```text
Read .tf files → read required_providers → download AWS provider
→ create .terraform/ → write .terraform.lock.hcl → ready
```

**`terraform plan`**
```text
Read .tf files → read terraform.tfstate (if exists) → call AWS to check current state
→ diff desired vs current → print execution plan
```

**`terraform apply`**
```text
Read .tf files → load AWS provider → provider uses AWS SDK
→ reads ~/.aws/credentials → authenticates → calls AWS APIs
→ creates EC2 → creates S3 → writes terraform.tfstate → backs up old state
```

**Terraform file lifecycle**
```text
provider.tf + main.tf
        │
        ▼  terraform init
.terraform/  +  .terraform.lock.hcl
        │
        ▼  terraform apply
terraform.tfstate  +  terraform.tfstate.backup
```

---

## 🔐 Terraform Authentication Flow

```text
aws configure → writes ~/.aws/credentials
        │
terraform apply → AWS provider → AWS SDK reads credentials
        │
Signs request → sends to AWS API → IAM checks permissions
        │
Allowed → resource created   |   Denied → AccessDenied error
```

---

## 🗂 Understanding Terraform-Generated Files

These files/folders appear automatically once you start running Terraform commands — understanding them is as important as understanding your own `.tf` code.

| File / Folder | Created By | What it is |
|---|---|---|
| **`.terraform/`** | `terraform init` | A hidden working directory holding downloaded **provider plugins** and (if used) **module source code**. Machine/OS-specific — never commit to Git, never share across teammates. |
| **`terraform-provider-aws.exe`** | `terraform init` | The actual compiled AWS provider plugin binary, stored inside `.terraform/providers/.../`. This is the executable Terraform calls under the hood to translate your HCL into real AWS API calls. The `.exe` extension appears on Windows; on Linux/macOS it has no extension. |
| **`.terraform.lock.hcl`** | `terraform init` | The **dependency lock file** — records the exact provider version(s) and cryptographic checksums used, ensuring everyone on the team (and CI/CD) uses identical provider versions. **This one SHOULD be committed to Git**, unlike the rest. |
| **`terraform.tfstate`** | `terraform apply` | The **state file** — a JSON file mapping your `.tf` configuration to real AWS resource IDs. Terraform uses this to know what already exists, so it can compute diffs on future `plan`/`apply` runs. Contains real resource metadata (sometimes sensitive) — **never commit to a public repo.** |
| **`terraform.tfstate.backup`** | `terraform apply` | An automatic backup of the **previous** state file, created right before Terraform overwrites `terraform.tfstate`. Acts as a safety net for manual recovery if state gets corrupted. |

> 💡 **Production tip:** In real-world/team projects, state is stored **remotely** (e.g., an S3 bucket + DynamoDB lock table) instead of locally, so multiple engineers can collaborate safely. See [Best Practices](#-best-practices).

**Quick recap per file:**
- **`.terraform/`** — machine-specific, safe to delete (`terraform init` rebuilds it), never commit.
- **`terraform-provider-aws.exe`** — the compiled provider binary itself, built on the AWS SDK for Go; Terraform Core talks to *this*, not directly to AWS.
- **`.terraform.lock.hcl`** — like `package-lock.json` (npm) or `poetry.lock` (Python) but for providers; **commit this one**.
- **`terraform.tfstate`** — JSON of resource IDs, metadata, and dependencies; used for drift detection and by `destroy`; never hand-edit.
- **`terraform.tfstate.backup`** — snapshot of the previous state, for manual recovery only (doesn't auto-restore infra).

---

## 🛠 Common Errors & Fixes

| Error | Cause | Fix |
|---|---|---|
| `NoCredentialProviders` | AWS CLI not configured | Run `aws configure` |
| `AccessDenied` | IAM user lacks permission | Attach the required policy (e.g. `AmazonEC2FullAccess`) |
| `BucketAlreadyExists` | S3 bucket names are global | Choose a globally unique `bucket` name |
| `InvalidAMIID.NotFound` | AMI ID doesn't exist in that region | Verify the AMI ID for your selected region |
| Provider version mismatch | `.terraform.lock.hcl` pins an old version | Run `terraform init -upgrade` |
| `Error: Backend initialization required` | Ran a command before `init` | Run `terraform init` first |

---

## 🧠 Skills Demonstrated

Infrastructure as Code (IaC) · Terraform fundamentals · AWS provider configuration · EC2 provisioning · S3 bucket creation · AWS CLI & IAM authentication · Terraform state management · Terraform workflow & lifecycle · Troubleshooting · Technical documentation

---

## 📸 Screenshots

| Step | Screenshot |
|---|---|
| Project directory structure | `Screenshot/Project Directory.png` |
| `provider.tf` configuration | `Screenshot/provider.png` |
| `main.tf` configuration | `Screenshot/main.png` |
| `terraform init` output | `Screenshot/terraform init.png` |
| `terraform validate` & `terraform fmt` output | `Screenshot/terraform validate and terraform fmt.png` |
| `terraform apply` output | `Screenshot/terraform apply.png` |
| EC2 instance created (AWS Console) | `Screenshot/EC2_Created.png` |
| S3 bucket created (AWS Console) | `Screenshot/S3-Bucket_Created.png` |
| `terraform destroy` output | `Screenshot/terraform destory.png` |

---

## 💼 Interview Questions

### Conceptual
1. **What is Terraform, and how does it differ from tools like Ansible or CloudFormation?**
   Terraform is a declarative, cloud-agnostic Infrastructure as Code tool that manages resource lifecycle via a state file; Ansible is primarily a configuration-management/procedural tool; CloudFormation is AWS-native/declarative but locked to AWS only.

2. **What is the difference between `terraform plan` and `terraform apply`?**
   `plan` is a dry run showing proposed changes without touching infrastructure; `apply` actually executes those changes against the real provider.

3. **What is a Terraform provider?**
   A plugin that lets Terraform interact with a specific platform's API (AWS, Azure, GCP, etc.), translating HCL resource blocks into API calls.

4. **What is the Terraform state file, and why is it important?**
   `terraform.tfstate` is a JSON record mapping configuration to real-world resource IDs; Terraform uses it to detect drift and compute what changed between runs. Losing it makes Terraform "forget" what it manages.

5. **Why shouldn't `terraform.tfstate` be committed to a public GitHub repo?**
   It can contain sensitive data (resource IDs, sometimes secrets/attributes) and reflects a specific environment; exposing it is a security risk and it isn't meant to be shared as source code.

6. **What is the purpose of `.terraform.lock.hcl`, and should it be committed?**
   It locks exact provider versions/checksums for reproducible builds across machines and CI/CD — yes, it **should** be committed (unlike `.terraform/` and the state files).

7. **What happens if you run `terraform apply` twice in a row without changes?**
   Terraform compares the current state to the desired configuration, finds no drift, and reports "No changes. Infrastructure is up-to-date." It's idempotent.

8. **What is idempotency in the context of Terraform?**
   Running the same configuration repeatedly produces the same end state — Terraform only changes what actually needs to change.

9. **What is the difference between a Terraform "resource" and a "data source"?**
   A `resource` block creates and manages a new object; a `data` block only **reads** information about an existing object that Terraform doesn't manage.

10. **How does Terraform authenticate with AWS in this project?**
    Through the AWS CLI credentials configured via `aws configure`, stored in `~/.aws/credentials`; the AWS provider reads them automatically — no hardcoded keys in `.tf` files.

### Practical / Scenario-based
11. **How would you migrate local Terraform state to a remote backend (e.g., S3)?**
    Add a `backend "s3" { }` block inside the `terraform { }` block specifying bucket, key, and region, then run `terraform init` again — Terraform will offer to migrate existing state.

12. **How do you prevent two people from applying Terraform at the same time?**
    Use state locking — e.g., an S3 backend paired with a DynamoDB table for locks, which Terraform uses natively to block concurrent applies.

13. **How would you handle secrets (like API keys) in Terraform instead of hardcoding them?**
    Use environment variables, `terraform.tfvars` (excluded via `.gitignore`), or a secrets manager (AWS Secrets Manager / SSM Parameter Store) referenced via data sources — never hardcode in `.tf` files.

14. **What happens if someone manually deletes a resource in the AWS Console that Terraform manages?**
    On the next `plan`/`apply`, Terraform detects the drift (resource no longer exists) and will propose recreating it, since state says it should exist but the provider reports otherwise.

15. **What's the difference between `terraform destroy` and manually deleting resources in the console?**
    `terraform destroy` removes exactly what's tracked in state in the correct dependency order and updates the state file; manual console deletion causes state drift and requires reconciliation (`terraform refresh`/`import`).

16. **Why do we need `terraform init` before anything else?**
    It downloads the required provider plugin(s) and sets up `.terraform/`; without it, Terraform has no provider to translate HCL into API calls.

17. **What is "drift" in Terraform?**
    A mismatch between the real infrastructure and what's recorded in state — e.g. someone deletes a resource manually outside Terraform.

18. **Why don't we hardcode AWS credentials inside `.tf` files?**
    It's a major security risk (secrets in version control); credentials should come from `~/.aws/credentials`, environment variables, or a secrets manager instead.

19. **What is `.terraform.lock.hcl` and why does it matter?**
    It pins the exact provider version and checksum used, so every teammate/CI run gets identical, reproducible provider behavior.

20. **What's the difference between Terraform "state" and "configuration"?**
    Configuration (`.tf` files) is the desired end state you write; state (`terraform.tfstate`) is Terraform's record of what actually exists right now.

21. **Can you edit `terraform.tfstate` directly?**
    You technically can, but you shouldn't — manual edits easily corrupt it; use `terraform state` subcommands (e.g. `mv`, `rm`, `import`) instead.

22. **Why use a remote backend instead of local state?**
    It enables team collaboration, state locking (prevents concurrent applies), and durability if a local machine is lost.

23. **What's the difference between `count` and `for_each`?**
    `count` creates N near-identical copies indexed by number; `for_each` creates one resource per key/value in a map or set, giving more stable, addressable resource identities.

24. **What are Terraform modules?**
    Reusable, self-contained packages of `.tf` configuration that can be called with different inputs — like functions for infrastructure.

25. **What is the Terraform dependency graph?**
    An internal DAG (directed acyclic graph) Terraform builds from resource references, determining the correct order to create/update/destroy resources.

26. **How does `terraform destroy` know the correct order to delete resources?**
    It walks the same dependency graph used for `apply`, but in reverse — dependents are destroyed before their dependencies.

27. **What is the purpose of resource `tags`?**
    Metadata for identification, cost allocation, automation, and access control — not required for the resource to function, but a best practice.

28. **What does `terraform fmt` actually change?**
    Only whitespace/style (indentation, alignment) — it never alters logic or resource behavior.

29. **What's the risk of using `*FullAccess` IAM policies, as this project does?**
    It violates least privilege — the user could modify/delete far more than Terraform needs; production setups should use a scoped custom policy.

30. **If `terraform apply` fails halfway through, what happens?**
    Terraform saves partial progress to state (whatever was successfully created), so re-running `apply` resumes from where it left off instead of starting over.

---

## 🛡 Best Practices

- ✅ **Never** commit `terraform.tfstate`, `terraform.tfstate.backup`, or `.terraform/` to version control.
- ✅ **Do** commit `.terraform.lock.hcl` for reproducible provider versions.
- ✅ Use a **remote backend** (S3 + DynamoDB locking) for any real/team project instead of local state.
- ✅ Follow the **principle of least privilege** for IAM policies — avoid `FullAccess` policies in production.
- ✅ Never hardcode AWS access keys/secret keys inside `.tf` files — rely on AWS CLI credentials, environment variables, or a secrets manager.
- ✅ Always run `terraform plan` before `terraform apply` and read the diff carefully.
- ✅ Use `terraform fmt` and `terraform validate` before every commit.
- ✅ Pin provider versions (`~> 6.0`) to avoid unexpected breaking changes.
- ✅ Tag every resource (`Name`, `Environment`, `Owner`) for cost tracking and organization.
- ✅ Destroy demo/learning infrastructure promptly to avoid unnecessary AWS charges.

---

## 🔮 Future Improvements

- [ ] Parameterize AMI ID, instance type, and bucket name using `variables.tf` + `terraform.tfvars`
- [ ] Add `outputs.tf` to expose EC2 public IP and S3 bucket ARN
- [ ] Migrate state to a remote **S3 backend** with **DynamoDB** state locking
- [ ] Split into reusable **modules** (`modules/ec2`, `modules/s3`)
- [ ] Add a **Security Group** resource instead of relying on defaults
- [ ] Introduce **Terraform Workspaces** for dev/stage/prod environments
- [ ] Add a **GitHub Actions** CI/CD pipeline to run `fmt`, `validate`, and `plan` on every PR
- [ ] Replace broad IAM policies with a custom least-privilege policy

---

## 🧹 Cleanup

To avoid ongoing AWS charges, always destroy resources once you're done experimenting:

```bash
terraform destroy
```

Type `yes` when prompted. Verify in the AWS Console that the EC2 instance is terminated and the S3 bucket is deleted.

---

## 📄 License

This project is licensed under the [MIT License](LICENSE) — free to use for learning and portfolio purposes.

---

### 🙋 Author

**Dushyant** — Built as a hands-on learning project to master Terraform fundamentals on AWS.

If this repo helped you, consider giving it a ⭐!