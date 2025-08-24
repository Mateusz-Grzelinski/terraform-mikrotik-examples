# at the time of writing:
# provider https://aws.amazon.com/marketplace/seller-profile?id=dc7a6553-b0c2-4a94-af73-358cca3866ca&ref_=beagle
# CHR RouterOS 7.15.1-c3da02b0-04c5-4539-b699-d01516d2df1a
# ami-0989af5bf0021a8ae 
data "aws_ami" "mikrotik" {
  most_recent = true

  filter {
    name   = "name"
    values = ["CHR RouterOS*"]
  }

  owners = ["aws-marketplace"] # Canonical
}