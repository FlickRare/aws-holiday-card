variable "domain_name" {
  type        = string
  description = "Project public domain name"
  default     = "knowyounetworks.dev"
}

# variable "project_subdomain" {
#   type        = string
#   description = "Project sub_domain to public domain name"
#   default     = "holiday-card"
# }

# variable "cdn_subdomain" {
#   type        = string
#   description = "CloudFront sub_domain to public domain name"
#   default     = "cdn"
# }

variable "static_media_s3" {
  type        = string
  description = "S3 bucket ID for static media assets"
  default     = "static-media443b289af865496f13c42aff8f"
}

variable "holiday_card_file" {
  type        = string
  description = "S3 filepath for holiday-card object"
  default     = "/app/holiday-card.png"
}

variable "holiday_card_ct_image" {
  type        = string
  description = "Current image tag for holiday-card app"
  default     = "v1.6"
}