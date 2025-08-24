
Bunch of examples of AWS networking using miktotik.

Not production ready.

---

# Gettings started

All folder in `./env` are seperate mikrotik mini-labs. 
Normal workflow applies: `terraform init; terraform plan; terraform apply -auto-approve`.
If output of terraform is masked, use:
`terraform output -json`

Tested under windows 11.
```
Terraform v1.12.2
on windows_amd64
+ provider registry.terraform.io/hashicorp/aws v6.7.0
+ provider registry.terraform.io/hashicorp/local v2.5.3
+ provider registry.terraform.io/hashicorp/null v3.2.4
+ provider registry.terraform.io/hashicorp/random v3.7.2
+ provider registry.terraform.io/hashicorp/template v2.2.0
+ provider registry.terraform.io/hashicorp/tls v4.1.0
```

There are 2 problems:
- bootstraping mikrotik is done with ssh - it does not work well. If facing problems just destroy everything and create again
- if bootstraping fails mikrotik will not unprotected
- for debugging mikoritk is destroyed each time apply is run

You must have mikrotik AMI available in AWS account.

Provision mikrotik AMI using: `env\mikrotik-ami`. Takes 10-20 min.

# Other notes

```powershell
terraform init

$env:TF_LOG="INFO" # optional

# best way to recreate router:
terraform apply -auto-approve -destroy -target module.router_in_office.aws_instance.this
terraform apply -auto-approve 

# this does not seem to work:
terraform apply -auto-approve -replace module.router_in_office.aws_instance.this
```

```
terraform console 

> module.vpc-cloud-native-with-s2s-vpn.s2s_connection

```