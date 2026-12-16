# variable "availability_zone1" {
#   type        = string
#   description = "1st availability zone of dual AZ configuation"
#   default     = "eu-east-2a"
# }

# variable "availability_zone2" {
#   type        = string
#   description = "2nd availability zone of dual AZ configuation"
#   default     = "eu-east-2b"
# }

variable "domain_name" {
  type        = string
  description = "Project public domain name"
  default     = "knowyounetworks.dev"
}

variable "static_media_s3" {
  type        = string
  description = "S3 bucket ID for static media assets"
  default     = "static-media443b289af865496f13c42aff8f"
}

variable "project_subdomain" {
  type        = string
  description = "Project sub_domain to public domain name"
  default     = "holiday-card"
}

variable "holiday_card_file" {
  type        = string
  description = "S3 filepath for holiday-card object"
  default     = "/app/holiday-card.png"
}

variable "cdn_subdomain" {
  type        = string
  description = "CloudFront sub_domain to public domain name"
  default     = "cdn"
}

variable "holiday_card_ct_image" {
  type        = string
  description = "Current image tag for holiday-card app"
  default     = "v1.4"
}