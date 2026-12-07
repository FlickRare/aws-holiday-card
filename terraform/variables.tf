variable "availability_zone1" {
  type        = string
  description = "1st availability zone of dual AZ configuation"
  default     = "eu-east-2a"
}

variable "availability_zone2" {
  type        = string
  description = "2nd availability zone of dual AZ configuation"
  default     = "eu-east-2b"
}