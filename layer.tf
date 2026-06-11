# Installs requirements.txt into src/layer/python/ and re-runs only when
# the file changes (trigger is the MD5 hash of requirements.txt).
resource "terraform_data" "pip_install" {
  triggers_replace = filemd5("${path.module}/src/requirements.txt")

  provisioner "local-exec" {
    command = <<-EOT
      python3 -m pip install \
        -r "${path.module}/src/requirements.txt" \
        -t "${path.module}/src/layer/python" \
        --upgrade \
        --quiet
    EOT
  }
}

data "archive_file" "layer" {
  type        = "zip"
  source_dir  = "${path.module}/src/layer"
  output_path = "${path.module}/src/layer.zip"

  depends_on = [terraform_data.pip_install]
}

resource "aws_lambda_layer_version" "dependencies" {
  filename             = data.archive_file.layer.output_path
  layer_name           = "${local.name_prefix}-dependencies"
  description          = "Python dependencies for ${local.name_prefix}"
  compatible_runtimes  = ["python3.13"]
  source_code_hash     = data.archive_file.layer.output_base64sha256
}
