variable "name" {
  description = "The unique image name"
  type        = string

  validation {
    condition     = var.name != ""
    error_message = "The image name MUST be not empty."
  }
  validation {
    condition     = length(var.name) >= 2 && length(var.name) <= 256
    error_message = "The image name MUST be between 2 and 256 characters long."
  }
  # Same pattern as the `repositoryName` constraint of the ECR CreateRepository API
  validation {
    condition     = can(regex("^(?:[a-z0-9]+(?:[._-][a-z0-9]+)*/)*[a-z0-9]+(?:[._-][a-z0-9]+)*$", var.name))
    error_message = "The image name MUST be lowercase alphanumeric and can contain periods, dashes, underscores and slashes. It MUST start and end with a letter or digit, and separators MUST NOT be repeated."
  }
}

variable "tags" {
  description = "A map of tags to add to ECR repository resource"
  type        = map(string)
  default     = {}
}

variable "image_tag_mutability" {
  description = "The tag mutability setting for the repository. Must be one of: `MUTABLE` or `IMMUTABLE`"
  type        = string
  default     = "IMMUTABLE"
}

variable "force_delete" {
  description = "Whether to force delete the repository. Must be one of: `true` or `false`"
  type        = bool
  default     = false
}

variable "encryption_type" {
  description = "The encryption type for the repository. Must be one of: `AES256` or `KMS`"
  type        = string
  default     = "AES256"
}

variable "kms_key" {
  description = "The KMS key to use for encryption. Only used if encryption_type is set to `KMS`"
  type        = string
  default     = ""
}

variable "scan_on_push" {
  description = "Whether to scan the repository on push. Must be one of: `true` or `false`"
  type        = bool
  default     = false
}

##############################
# ECR lifecycle policy
##############################
variable "create_ecr_lifecycle_policy" {
  description = "Whether to create an ECR lifecycle policy for the repository. Must be one of: `true` or `false`"
  type        = bool
  default     = true
}

variable "max_image_count" {
  description = "The maximum number of images to keep in the repository"
  type        = number
  default     = 20
}

variable "untagged_image_expiration_days" {
  description = "The number of days to keep untagged images in the repository"
  type        = number
  default     = 5
}

variable "protected_tags" {
  description = "The pattern list to match image tags to protect from deletion"
  type        = list(string)
  default     = []
}

##############################
# ECR repository policy
##############################
variable "full_access_principals" {
  description = "Principal ARNs to provide with full access to the ECR"
  type        = list(string)
  default     = []
}

variable "readonly_access_principals" {
  description = "Principal ARNs to provide with readonly access to the ECR"
  type        = list(string)
  default     = []
}
