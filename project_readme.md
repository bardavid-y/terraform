# Terraform Multi-Environment Infrastructure (Local & Kubernetes)

An Infrastructure as Code (IaC) project built with Terraform that manages isolated `dev`, `test`, and `prod` environments using Terraform Workspaces. The configuration dynamically generates environment-specific local configuration files as well as Kubernetes Namespaces and ConfigMaps on a local K3s cluster.

## Architecture & Resources

For each active workspace (`dev`, `test`, `prod`), Terraform provisions:

1. **Random Identifiers (`hashicorp/random`)**
   * `random_pet.project_name`: Generates a unique, two-word project identifier per environment.
   * `random_password.app_password`: Generates a 12-character alphanumeric password marked as sensitive.

2. **Local Configuration Files (`hashicorp/local`)**
   * `output/<environment>/hello.txt`: Greeting file referencing the generated project name.
   * `output/<environment>/settings.json`: JSON-encoded configuration containing `project`, `environment`, `owner`, and `port`.
   * `output/<environment>/secret.txt`: Sensitive file storing the generated password with `0600` file permissions.

3. **Kubernetes Resources (`hashicorp/kubernetes`)**
   * `kubernetes_namespace_v1.app_ns`: Dedicated namespace named `<environment>-<random_pet_name>`.
   * `kubernetes_config_map_v1.app_config`: ConfigMap named `app-config` inside the environment's namespace storing `environment`, `owner`, and `port`.

## Project Structure

```text
.
├── versions.tf       # Terraform & provider version constraints (local, random, kubernetes)
├── variables.tf      # Input variable declarations (environment, project_owner, app_port)
├── main.tf           # Resource definitions for random values, local files, and K8s objects
├── outputs.tf        # Outputs for project_name, settings_file path, and sensitive app_password
├── dev.tfvars        # Variable overrides for development (port 3000)
├── test.tfvars       # Variable overrides for testing (port 4000)
├── prod.tfvars       # Variable overrides for production (port 5000)
├── .terraform.lock.hcl # Locked provider versions and checksums
└── .gitignore        # Excludes .terraform/, *.tfstate, terraform.tfstate.d/, and output/
```

## Prerequisites

* [Terraform](https://developer.hashicorp.com/terraform/install) (`>= 1.5`)
* A running local Kubernetes cluster (e.g., K3s, kind, or Docker Desktop) with `kubectl` configured at `~/.kube/config` (context: `default`).

## Usage

### 1. Initialize the Working Directory
Download the required providers (`local`, `random`, `kubernetes`):
```bash
terraform init
```

### 2. Provision Environments via Workspaces

**Development:**
```bash
terraform workspace new dev
terraform apply -var-file="dev.tfvars"
```

**Testing:**
```bash
terraform workspace new test
terraform apply -var-file="test.tfvars"
```

**Production:**
```bash
terraform workspace new prod
terraform apply -var-file="prod.tfvars"
```

### 3. Verify Outputs & Kubernetes Resources

View Terraform outputs (and reveal the sensitive password):
```bash
terraform output
terraform output -raw app_password
```

Inspect the created Kubernetes namespaces and ConfigMaps:
```bash
kubectl get namespaces
kubectl get configmap -n <namespace-name> -o yaml
```

### 4. Tear Down an Environment
To destroy resources for a specific environment without affecting others:
```bash
terraform workspace select test
terraform destroy -var-file="test.tfvars"
```