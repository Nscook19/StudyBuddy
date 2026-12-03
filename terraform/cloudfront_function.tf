resource "aws_cloudfront_function" "api_rewrite" {
  name    = "studybuddy-api-rewrite"
  runtime = "cloudfront-js-2.0"
  comment = "Remove the API prefix before forwarding to FastAPI"
  publish = true

  code = <<-EOF
    function handler(event) {
      var request = event.request;
      request.uri = request.uri.replace(/^\/api\//, "/");
      return request;
    }
  EOF
}
