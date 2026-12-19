variable "domain_name" {
  type        = string
  description = "Project public domain name"
  default     = "hightower-holidays.dev"
}

variable "static_media_s3" {
  type        = string
  description = "S3 bucket ID for static media assets"
  default     = "static-media443b289af865496f13c42aff8f"
}

variable "holiday_card_ct_image" {
  type        = string
  description = "Current image tag for holiday-card app"
  default     = "latest"
}