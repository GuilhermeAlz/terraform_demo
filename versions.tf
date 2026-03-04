terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # ╔═══════════════════════════════════════════════════════════════════╗
  # ║  PONTO DE DISCUSSÃO: State Remoto                                ║
  # ║                                                                   ║
  # ║  Em um time real, o state ficaria em um backend remoto:           ║
  # ║                                                                   ║
  # ║  backend "s3" {                                                   ║
  # ║    bucket         = "meu-bucket-terraform-state"                  ║
  # ║    key            = "demo/terraform.tfstate"                      ║
  # ║    region         = "us-east-1"                                   ║
  # ║    encrypt        = true                                          ║
  # ║    dynamodb_table = "terraform-lock"  # Lock para evitar          ║
  # ║  }                                    # conflitos em paralelo     ║
  # ║                                                                   ║
  # ║  Para a demo, usamos o state local (padrão).                      ║
  # ╚═══════════════════════════════════════════════════════════════════╝
}
