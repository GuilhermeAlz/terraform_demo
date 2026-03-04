# =============================================================================
# VARIÁVEIS - Tornando o código reutilizável
# =============================================================================
# Variáveis permitem usar o MESMO código para diferentes ambientes
# (Dev, Staging, Prod) apenas trocando os valores.
#
# Pense nas variáveis como "parâmetros" da sua infraestrutura.
# Cada variável tem:
#   - description: Documenta o propósito (obrigatório em boas práticas)
#   - type:        Tipo do dado (string, number, bool, list, map)
#   - default:     Valor padrão (opcional - se não definido, será pedido)
#   - validation:  Regras de validação (opcional)
# =============================================================================

# -----------------------------------------------------------------------------
# Variáveis de Região e Ambiente
# -----------------------------------------------------------------------------
variable "aws_region" {
  description = "Região da AWS onde os recursos serão criados"
  type        = string
  default     = "us-east-1"

  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-[0-9]{1}$", var.aws_region))
    error_message = "A região deve ser um código válido da AWS (ex: us-east-1, sa-east-1)."
  }
}

variable "environment" {
  description = "Ambiente de deploy (dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "O ambiente deve ser: dev, staging ou prod."
  }
}

variable "project_name" {
  description = "Nome do projeto, usado como prefixo nos nomes dos recursos"
  type        = string
  default     = "terraform-demo"
}

# -----------------------------------------------------------------------------
# Variáveis de Rede
# -----------------------------------------------------------------------------
variable "vpc_cidr" {
  description = "Bloco CIDR da VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "Bloco CIDR da sub-rede pública"
  type        = string
  default     = "10.0.1.0/24"
}

# -----------------------------------------------------------------------------
# Variáveis de Computação
# -----------------------------------------------------------------------------
variable "instance_type" {
  description = "Tipo da instância EC2 (tamanho do servidor)"
  type        = string
  default     = "t2.micro"

  # ╔═══════════════════════════════════════════════════════════════╗
  # ║  FASE 4: Altere o valor de t2.micro para t3.micro no        ║
  # ║  arquivo terraform.tfvars para demonstrar a atualização.     ║
  # ╚═══════════════════════════════════════════════════════════════╝
}

# -----------------------------------------------------------------------------
# Variáveis de Segurança
# -----------------------------------------------------------------------------
variable "allowed_ssh_cidr" {
  description = "Bloco CIDR permitido para acesso SSH (restrinja em produção!)"
  type        = string
  default     = "0.0.0.0/0"

  # Em produção, use seu IP específico: "203.0.113.50/32"
}
