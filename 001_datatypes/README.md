# Terraform Fundamentals

A hands-on Terraform learning project covering input variables, data types, validation, variable files, outputs, providers, modules, state, workspaces, planning, and applying changes.

> This repository is for learning. The current configuration creates local `random_string` resources only; it does not create Azure, AWS, or Google Cloud infrastructure.

## What this project teaches

- How Terraform configuration files work together
- How to declare and assign input variables
- How `terraform.tfvars`, `*.auto.tfvars`, and explicit `-var-file` values are loaded
- How lists, maps, strings, numbers, and validation work
- How providers and provider versions are declared
- How a root module calls a reusable child module
- How module inputs and outputs flow through a configuration
- What `terraform init`, `validate`, `plan`, and `apply` do
- How Terraform state and workspaces work
- How values are commonly supplied in enterprise environments

## Repository structure

```text
Terraform_Learning/
├── README.md
└── 001_datatypes/
    ├── version.tf
    ├── provider.tf
    ├── Variables.tf
    ├── main.tf
    ├── output.tf
    ├── default.auto.tfvars
    ├── environments/
    │   ├── dev.tfvars
    │   ├── test.tfvars
    │   └── prod.tfvars
    └── modules/
        └── random_strings/
            ├── main.tf
            ├── variables.tf
            └── outputs.tf
```

Generated directories and files such as `.terraform/`, `*.tfstate`, `*.tfstate.*`, and `*.tfplan` are intentionally not part of the source architecture and should not be committed.

## Architecture

```mermaid
flowchart LR
    A[default.auto.tfvars] --> B[Root input variables]
    E[Explicit environment .tfvars] -. selected with -var-file .-> B
    B --> C[Root module]
    C --> D[Child module: random_strings]
    D --> P[HashiCorp Random provider]
    P --> R[random_string resources]
    R --> MO[Child module outputs]
    MO --> RO[Root outputs]
    R --> S[Workspace state]
    RO --> S
```

The solid path is used when running Terraform without an explicit variable file. The dotted path is used when a command includes an environment file such as `-var-file="environments/dev.tfvars"`.

## How the Terraform files work together

| File | Responsibility |
|---|---|
| `version.tf` | Defines the supported Terraform CLI version and required provider versions. |
| `provider.tf` | Configures the Random provider in the root module. |
| `Variables.tf` | Declares root input names, types, and validation rules. |
| `default.auto.tfvars` | Automatically assigns root input values. |
| `main.tf` | Defines local values and calls the child module. |
| `output.tf` | Exposes useful values from the root module. |
| `environments/*.tfvars` | Stores values intended for a specific environment. |
| `modules/random_strings/variables.tf` | Declares the child module's input contract. |
| `modules/random_strings/main.tf` | Declares the provider dependency and creates random strings. |
| `modules/random_strings/outputs.tf` | Returns generated values to the calling root module. |

Terraform reads all `.tf` files in one directory as a single module. File names help humans organize the configuration, but Terraform combines their contents before evaluating them.

## Input variables and data types

Declaring a variable does not assign its value. It defines an input contract:

```hcl
variable "application_name" {
  type = string

  validation {
    condition     = length(var.application_name) < 12
    error_message = "Application name must be less than 12 characters"
  }
}
```

This declaration says:

1. Terraform expects an input named `application_name`.
2. Its value must be a string.
3. The string must contain fewer than 12 characters.
4. Other configuration can read it as `var.application_name`.

Examples of types used in this project:

```hcl
# String
environment = "development"

# Number
vm_num = 2

# List of strings
region = ["eastus", "westus"]

# Map of strings
tags = {
  environment = "development"
  owner       = "terraform-learning"
}
```

## Assigning values with `default.auto.tfvars`

Terraform automatically loads files whose names end in:

```text
.auto.tfvars
.auto.tfvars.json
```

Therefore, `default.auto.tfvars` is loaded automatically:

```hcl
application_name     = "ilyasapp"
environment          = "development"
location             = "eastus"
region               = ["eastus", "westus"]
random_string_length = 6
resource_group_name  = "rg-demo-development"
vm_num               = 2
supported_locations  = ["eastus", "westus"]

tags = {
  environment = "development"
  owner       = "terraform-learning"
}
```

The word `default` is only a descriptive name. The `.auto.tfvars` suffix causes automatic loading.

The assignment flow is:

```mermaid
flowchart TD
    A[default.auto.tfvars<br/>application_name = ilyasapp] --> B[Variables.tf<br/>variable application_name]
    B --> C[var.application_name]
    C --> D[locals, resources, modules, and outputs]
```

## Variable precedence

If the same input is assigned more than once, Terraform uses precedence rules. From lower to higher precedence:

1. `TF_VAR_name` environment variables
2. `terraform.tfvars`
3. `terraform.tfvars.json`
4. `*.auto.tfvars` and `*.auto.tfvars.json`, processed in lexical order
5. `-var-file` and `-var` command-line options, processed in command order

For example, this command overrides the value in `default.auto.tfvars`:

```powershell
terraform plan -var="environment=testing"
```

An explicit environment file can be selected with:

```powershell
terraform plan -var-file="environments/dev.tfvars"
```

Important: Terraform still loads `default.auto.tfvars`. Inputs from the later, explicit `-var-file` override matching automatic values.

Every assignment in a `.tfvars` file should have a matching `variable` block. The current environment files contain learning examples such as `enabled`, `region_set`, and `sku_settings` that are not yet declared in `Variables.tf`. Terraform warns about those names and ignores them until matching declarations are added.

## Providers and versions

Terraform Core does not know how to generate random values or manage cloud resources by itself. Providers are plugins that implement resource types and data sources.

The root module declares the Random provider in `version.tf`:

```hcl
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.9"
    }
  }
}
```

The constraint `~> 3.9` allows compatible releases in the 3.x line starting at 3.9, but not version 4.0.

The provider is configured in `provider.tf`:

```hcl
provider "random" {}
```

The empty block is valid because this provider does not require credentials or a region.

Running `terraform init` downloads the provider and creates or updates `.terraform.lock.hcl`. The lock file records the exact selected provider version and checksums and should normally be committed.

## What is a Terraform module?

A module is a collection of Terraform files in one directory. It behaves like a reusable function:

```text
inputs -> module logic and resources -> outputs
```

The `001_datatypes` directory is the **root module**. `modules/random_strings` is a **child module**.

Modules are useful for:

- Reusing infrastructure patterns
- Applying the same standards in every environment
- Hiding implementation details behind clear inputs and outputs
- Grouping related resources
- Maintaining a component in one place

Typical enterprise modules represent components such as networks, virtual machines, Kubernetes clusters, storage accounts, databases, or application services.

### Calling the child module

The root module calls it in `main.tf`:

```hcl
module "regional_random_strings" {
  source = "./modules/random_strings"

  regions       = var.region
  string_length = var.random_string_length
}
```

The names on the left are inputs expected by the child module. The values on the right come from the root module.

### Child module inputs

```hcl
variable "regions" {
  type = list(string)
}

variable "string_length" {
  type = number
}
```

### Resources inside the child module

```hcl
resource "random_string" "this" {
  count = length(var.regions)

  length  = var.string_length
  upper   = false
  special = false
}
```

For this input:

```hcl
regions = ["eastus", "westus"]
```

`length(var.regions)` evaluates to `2`, so Terraform creates:

```text
module.regional_random_strings.random_string.this[0]
module.regional_random_strings.random_string.this[1]
```

The separate resource argument:

```hcl
length = var.string_length
```

controls how many characters are generated in each string. With a value of `6`, possible results are `a7k2mq` and `p9x4bn`.

### Child module outputs

```hcl
output "strings_by_region" {
  value = zipmap(var.regions, random_string.this[*].result)
}
```

`random_string.this[*].result` gathers all generated strings into a list. `zipmap` combines the region list and result list into a map:

```hcl
{
  eastus = "a7k2mq"
  westus = "p9x4bn"
}
```

The root module reads the child output as:

```hcl
module.regional_random_strings.strings_by_region
```

### Moving existing resources into the module

The random strings originally existed directly in the root module at these addresses:

```text
random_string.list[0]
random_string.list[1]
```

After refactoring, their new addresses are:

```text
module.regional_random_strings.random_string.this[0]
module.regional_random_strings.random_string.this[1]
```

Terraform normally treats an address change as deleting the old objects and creating new ones. The root `main.tf` uses `moved` blocks to preserve the existing objects:

```hcl
moved {
  from = random_string.list[0]
  to   = module.regional_random_strings.random_string.this[0]
}

moved {
  from = random_string.list[1]
  to   = module.regional_random_strings.random_string.this[1]
}
```

These blocks tell Terraform that the resource identity moved to a new address. They prevent unnecessary replacement when the resource arguments have not otherwise changed. Always inspect the resulting plan before applying a refactor.

## Provider behavior inside modules

The child module declares that it requires the Random provider. The root module owns the provider configuration, which is inherited by the child module.

```mermaid
flowchart TD
    A[Root required_providers] --> B[Install/select Random provider]
    C[Root provider random configuration] --> D[Child module]
    B --> D
    D --> E[random_string resources]
```

Reusable child modules should declare their provider requirements, but provider configuration usually remains in the root module. Explicit provider mapping is mainly needed for aliases or multiple provider configurations.

## Terraform command lifecycle

The usual workflow is:

```mermaid
flowchart LR
    A[Write configuration] --> B[terraform fmt]
    B --> C[terraform init]
    C --> D[terraform validate]
    D --> E[terraform plan]
    E --> F{Review and approve}
    F -->|Approved| G[terraform apply]
    F -->|Rejected| A
    G --> H[Providers act]
    H --> I[State updated]
    I --> J[terraform output]
```

### 1. Format

```powershell
terraform fmt -recursive
```

Formats Terraform files consistently. It does not contact providers or change resources.

### 2. Initialize

```powershell
terraform init
```

Terraform:

1. Initializes the backend used for state.
2. Discovers child modules.
3. Downloads required providers.
4. Creates or checks `.terraform.lock.hcl`.
5. Prepares `.terraform/` as a local working directory.

Run it after cloning the repository, adding a module, changing a provider requirement, or changing backend configuration.

### 3. Validate

```powershell
terraform validate
```

Checks configuration syntax, references, types, and provider schemas. It does not prove that credentials are valid or that a cloud deployment will succeed.

### 4. Plan

```powershell
terraform plan
```

Terraform:

1. Loads configuration and variable values.
2. Reads the active workspace's state.
3. Refreshes managed resources when appropriate.
4. Builds a dependency graph.
5. Compares desired configuration with current state and remote objects.
6. Displays proposed create, update, replace, and destroy actions.

A plan is a preview. It does not normally make the proposed infrastructure changes.

Plan symbols include:

| Symbol | Meaning |
|---|---|
| `+` | Create |
| `~` | Update in place |
| `-` | Destroy |
| `-/+` | Destroy and recreate |
| `<=` | Read a data source |

### 5. Save and inspect a plan

```powershell
terraform plan -out="development.tfplan"
terraform show "development.tfplan"
```

A saved plan is a binary artifact containing the exact proposed actions. It may contain sensitive values, so do not commit it.

### 6. Apply

```powershell
terraform apply "development.tfplan"
```

When applying a saved plan, Terraform executes exactly that approved plan. Without a saved plan, `terraform apply` calculates a new plan and asks for confirmation.

During apply, Terraform:

1. Uses the dependency graph to determine operation order.
2. Calls provider APIs.
3. Waits for operations to finish.
4. Records resource identities and attributes in state.
5. Calculates and displays outputs.

For this project, apply creates one `random_string` resource per region. It does not create cloud infrastructure.

### 7. Inspect outputs and state

```powershell
terraform output
terraform output random_strings
terraform state list
terraform show
```

## State explained

Terraform state maps configuration addresses to real managed objects and stores attributes needed for future comparisons.

```mermaid
flowchart LR
    C[Desired configuration] --> P[Terraform plan]
    S[Terraform state] --> P
    R[Provider/remote objects] --> P
    P --> A[Terraform apply]
    A --> R
    A --> S
```

State is not just a log. Terraform depends on it to know which real object belongs to a resource address such as:

```text
module.regional_random_strings.random_string.this[0]
```

Never manually edit state JSON. Use Terraform state commands when state operations are necessary.

Local state files can contain sensitive information. Enterprise projects normally use a remote backend with locking, encryption, access control, and backups, such as HCP Terraform, Azure Storage, Amazon S3 with an appropriate locking mechanism, or Google Cloud Storage.

## Workspaces

Terraform CLI workspaces provide separate state instances for the same configuration.

```powershell
terraform workspace list
terraform workspace show
terraform workspace select dev
terraform workspace select test
terraform workspace select default
```

Conceptually:

```text
Same Terraform configuration
├── default workspace -> default state
├── dev workspace     -> development state
└── test workspace    -> testing state
```

Selecting a workspace changes the active state. It does **not** automatically select a matching `.tfvars` file.

Correct explicit usage looks like:

```powershell
terraform workspace select dev
terraform plan -var-file="environments/dev.tfvars"

terraform workspace select test
terraform plan -var-file="environments/test.tfvars"
```

Because `default.auto.tfvars` is always loaded, its values remain the base values in every workspace unless an explicit environment file or higher-precedence source overrides them.

Many enterprises prefer separate root configurations or HCP Terraform workspaces for environments rather than relying only on CLI workspaces. This creates clearer permissions, credentials, approvals, and failure boundaries.

## Enterprise value assignment

Enterprise teams usually separate values by sensitivity and ownership.

| Value type | Typical source |
|---|---|
| Variable declarations and validation | `variables.tf` in source control |
| Safe environment configuration | Reviewed `.tfvars` files or HCP Terraform variable sets |
| Passwords, tokens, and private keys | Vault, cloud secret manager, or CI/CD secret store |
| Provider authentication | Workload identity, managed identity, OIDC, or short-lived environment variables |
| Organization-wide standards | Shared modules and policy controls |

Typical delivery flow:

```mermaid
flowchart TD
    D[Developer changes Terraform] --> PR[Pull request]
    PR --> CI[CI: fmt, validate, security checks]
    CI --> PL[Create environment-specific plan]
    TV[Safe tfvars / variable sets] --> PL
    SM[Secret manager / workload identity] --> PL
    PL --> RV[Human or policy review]
    RV -->|Approved| AP[Apply saved plan]
    AP --> RB[Encrypted remote backend]
    AP --> CP[Cloud/provider APIs]
```

Secrets should not be placed in committed `.tfvars`, plan, or state files. Marking a variable `sensitive = true` hides it from normal CLI output but does not prevent it from being stored in state.

## Complete learning workflow

From the repository root:

```powershell
cd .\001_datatypes

terraform fmt -recursive
terraform init
terraform validate
terraform workspace list
terraform plan
terraform apply
terraform output
terraform state list
```

To learn environment selection:

```powershell
terraform workspace select dev
terraform plan -var-file="environments/dev.tfvars"

terraform workspace select test
terraform plan -var-file="environments/test.tfvars"
```

Always read the plan before approving apply. Pay special attention to destroy and replacement actions.

## Windows Application Control troubleshooting

On this machine, the Chocolatey shim at the following location is unsigned and may be blocked by Windows Application Control:

```text
C:\ProgramData\chocolatey\bin\terraform.exe
```

The signed HashiCorp executable is installed at:

```text
C:\ProgramData\chocolatey\lib\terraform\tools\terraform.exe
```

For the current PowerShell session, use:

```powershell
Set-Alias terraform "C:\ProgramData\chocolatey\lib\terraform\tools\terraform.exe"
terraform version
```

This is an executable-resolution issue, not a Terraform configuration error. Do not disable organizational security controls to bypass it.

## Common errors and their meaning

### No value for required variable

The variable has no default and no value was supplied:

```text
Error: No value for required variable
```

Supply it through an automatic file, explicit `-var-file`, `-var`, `TF_VAR_name`, CI/CD system, or HCP Terraform variable.

### Value for undeclared variable

A `.tfvars` file contains a name with no matching `variable` block:

```text
Warning: Value for undeclared variable
```

Declare the variable or remove the unused assignment.

### Missing required provider

Run:

```powershell
terraform init
```

### Module not installed

Terraform detected a new or changed module call. Run:

```powershell
terraform init
```

### Application Control policy has blocked this file

Windows blocked the unsigned Chocolatey shim before Terraform started. Use the signed executable or the PowerShell alias shown above.

## Practice exercises

1. Change `random_string_length` from `6` to `8`, run `terraform plan`, and explain why replacement is proposed.
2. Add a third region and observe how `count` adds another module resource instance.
3. Add declarations for `enabled`, `region_set`, and `sku_settings` using `bool`, `set(string)`, and `object` types.
4. Output the module's `results` list in addition to `strings_by_region`.
5. Compare `terraform plan` in the `dev` and `test` workspaces.
6. Save a plan, inspect it with `terraform show`, and apply the saved plan.
7. Replace `count` with `for_each` and observe how resource addresses become keyed by region name.
8. Configure a remote backend in a separate learning exercise; never migrate important state without a backup and review.

## Knowledge check

1. What is the difference between declaring a variable and assigning its value?
2. Why does Terraform automatically load `default.auto.tfvars`?
3. What is the difference between `length(var.regions)` and `length = 6`?
4. Why does a child module declare `required_providers` when the root configures the provider?
5. What does `terraform init` download and prepare?
6. Why should a plan be reviewed before apply?
7. What information does Terraform state provide?
8. Does selecting the `dev` workspace automatically load `dev.tfvars`?
9. Why should plan and state files not be committed publicly?
10. Where should production secrets come from?

## Answers

1. A declaration defines an input contract; assignment supplies its actual value.
2. Its filename ends in `.auto.tfvars`.
3. The function counts list items; the resource argument controls generated string size.
4. Each reusable module declares its dependencies, while provider configuration normally belongs to the root.
5. It initializes the backend, modules, providers, lock-file selections, and local working directory.
6. Apply can create, modify, replace, or destroy managed objects.
7. It maps resource addresses to managed objects and stores attributes Terraform needs for comparison.
8. No. A workspace selects state, not a variable file.
9. They can contain sensitive values and are generated artifacts rather than source configuration.
10. A managed secret store, workload identity, or protected CI/CD/HCP Terraform variables.

## Before publishing this repository

Before making the repository public:

1. Add a Terraform-focused `.gitignore`.
2. Ensure state, state backups, plan files, `.terraform/`, crash logs, and secret variable files are excluded.
3. Review every tracked file for credentials and sensitive values.
4. Commit `.terraform.lock.hcl` for reproducible provider selection.
5. Run formatting and validation.
6. Review the final Git diff before pushing.

The repository should contain reusable configuration and documentation—not local state, cached providers, saved plans, or secrets.
