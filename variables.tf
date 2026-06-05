variable "name" {
  type = string
}
variable "environment" {
  type = string
}
variable "vpc_id" {
  type = string
}
variable "subnet_id" {
  type = string
}
variable "instance_count" {
  type    = number
  default = 4
}
variable "instance_type" {
  type    = string
  default = "t2.small"
}
variable "key_name" {
  type = string
}
variable "github_runner_token" {
  type      = string
  sensitive = true
}
variable "github_repo_url" {
  type = string
}
variable "runner_labels" {
  type    = string
  default = "self-hosted,linux,x64"
}
