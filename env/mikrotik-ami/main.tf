locals {
  mikrotik_image_name = "chr-7.19.3.img"
  mikrotik_image_version = "7.19.3" # just for tagging
}

resource "random_uuid" "s3uuid" {}
resource "aws_s3_bucket" "mikrotik-vm-holder" {
  bucket = "mikrotik-vm-holder-${random_uuid.s3uuid.result}"
}

resource "aws_s3_object" "mikrotik_images" {
  bucket      = aws_s3_bucket.mikrotik-vm-holder.id
  key         = each.key
  source      = "${path.module}/${each.key}"
  for_each    = toset(["chr-7.19.3.img", "chr-7.19.3.sha256"])
  # toset(["chr-7.19.3.vmdk", "chr-7.19.3.img", "chr-7.19.3.vhdx", "chr-7.19.3.sha256"])
  source_hash = filemd5("${path.module}/${each.key}")
}

resource "aws_ebs_snapshot_import" "mikrotik-imported-snapshot" {
  disk_container {
    format = "RAW"
    user_bucket {
      s3_bucket = aws_s3_bucket.mikrotik-vm-holder.id
      s3_key    = local.mikrotik_image_name
    }
  }

  role_name  = aws_iam_role.vmimport.id
  depends_on = [aws_s3_object.mikrotik_images]
}

resource "aws_ami" "mikrotik_ami" {
  name                = "RouterOS ${local.mikrotik_image_name}"
  virtualization_type = "hvm"
  architecture        = "x86_64"
  root_device_name    = "/dev/sda1"

  ebs_block_device {
    device_name           = "/dev/sda1"
    snapshot_id           = aws_ebs_snapshot_import.mikrotik-imported-snapshot.id
    volume_size           = 1
    delete_on_termination = true
    volume_type           = "gp3"
  }

  tags = {
    Name = "mikrotik-ami",
    Version = local.mikrotik_image_version
  }
}


resource "aws_iam_role" "vmimport" {
  name = "vmimport"

  assume_role_policy = file("${path.module}/builder-trust-policy.json")
}

resource "aws_iam_role_policy" "vmimport_policy" {
  name   = "vmimportPolicy"
  role   = aws_iam_role.vmimport.id
  policy = file("${path.module}/builder-role-policy.json")
}

# manual import process

# aws iam create-role --role-name vmimport --assume-role-policy-document "file://trust-policy.json"
# aws iam put-role-policy --role-name vmimport --policy-name vmimport --policy-document "file://./role-policy.json"

# aws ec2 import-snapshot --description "mikrotikk" --disk-container="file://mik.json"
# vmdk failed to import
# aws ec2 describe-import-snapshot-tasks


# aws ec2 register-image --name "mikro" --root-device-name "/dev/sda1" --virtualization-type "hvm" --block-device-mappings '{"DeviceName":"/dev/sda1","Ebs":{"DeleteOnTermination":true,"Iops":3000,"SnapshotId":"snap-06bc6ead09c1cc557","VolumeSize":1,"VolumeType":"gp3","Throughput":125}}' --architecture "x86_64" 

# random config
# /ip/address/add address=192.168.8.0 comment="from mati" network=255.255.255.0 interface=lo
