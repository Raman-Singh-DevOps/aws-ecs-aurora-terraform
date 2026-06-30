variable "waf_web_acl_name" {
  description = "Name of the WAFv2 WebACL."
  type        = string
}

variable "alb_arn" {
  description = "ARN of the Application Load Balancer to associate with the WebACL."
  type        = string
}
