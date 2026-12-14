variable "domain_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "distribution_hosted_zone_id" {
  type = string
}

variable "distribution_domain_name" {
  type = string
}

variable "distribution_aliases" {
  type    = set(string)
}