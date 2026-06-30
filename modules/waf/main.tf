###############################################################################
# WAFv2 regional WebACL associated with the Application Load Balancer.
###############################################################################

resource "aws_wafv2_web_acl" "this" {
  name  = var.waf_web_acl_name
  scope = "REGIONAL"

  default_action {
    allow {}
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${var.waf_web_acl_name}-metrics"
    sampled_requests_enabled   = true
  }

  # Add managed rule groups or custom rules here as needed.
}

resource "aws_wafv2_web_acl_association" "this" {
  resource_arn = var.alb_arn
  web_acl_arn  = aws_wafv2_web_acl.this.arn
}
