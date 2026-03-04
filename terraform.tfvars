# =============================================================================
# VALORES DAS VARIÁVEIS - Configuração do ambiente
# =============================================================================
# Este arquivo define os valores concretos para as variáveis.
# É aqui que você personaliza a infraestrutura para cada ambiente.
#
# O Terraform carrega automaticamente arquivos chamados:
#   - terraform.tfvars
#   - *.auto.tfvars
#
# Para outros nomes, use: terraform plan -var-file="prod.tfvars"
#
# DICA PARA A APRESENTAÇÃO:
# Mostre como basta trocar os valores aqui para mudar o ambiente
# inteiro, sem alterar nenhuma linha do main.tf!
# =============================================================================

# --- Configuração Geral ---
aws_region   = "us-east-1"
environment  = "dev"
project_name = "terraform-demo"

# --- Configuração de Rede ---
vpc_cidr    = "10.0.0.0/16"
subnet_cidr = "10.0.1.0/24"

# --- Configuração de Computação ---
instance_type = "t3.micro" # Free Tier eligible!

# ╔═══════════════════════════════════════════════════════════════════════╗
# ║  FASE 4 - DEMONSTRAÇÃO DE MUDANÇA:                                  ║
# ║                                                                      ║
# ║  1. Altere instance_type de "t2.micro" para "t3.micro"              ║
# ║  2. Execute: terraform plan                                          ║
# ║     → Observe que o Terraform detecta a mudança e mostra             ║
# ║       "~ update in-place" (atualiza sem recriar!)                    ║
# ║  3. Execute: terraform apply                                         ║
# ║     → O Terraform atualiza apenas o que mudou                        ║
# ║                                                                      ║
# ║  Você também pode alterar o environment para "staging" ou "prod"     ║
# ║  para mostrar como as tags e nomes mudam automaticamente.            ║
# ╚═══════════════════════════════════════════════════════════════════════╝

# --- Configuração de Segurança ---
allowed_ssh_cidr = "0.0.0.0/0" # ⚠️  Em produção, use seu IP: "SEU_IP/32"
