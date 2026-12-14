variable "prefix" {
  description = "Prefix added in front of the generated name"
  type        = string
  default     = "lab"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.prefix))
    error_message = "The prefix may only contain lowercase letters, digits and dashes."
  }
}

variable "length" {
  description = "Number of words in the random part of the name"
  type        = number
  default     = 2
}
