output "ami_id" {
  value = data.aws_ami.my_machine.id
}

output "ami_name" {
  value = data.aws_ami.my_machine.name
}

output "ec2-application"{
	value = "ssh -i ~/.ssh/terraform-safe-key ec2-user@${aws_instance.application.public_ip}"
}
output "ec2-jenkins"{
        value = "ssh -i ~/.ssh/terraform-safe-key ec2-user@${aws_instance.jenkins.public_ip}"
}
