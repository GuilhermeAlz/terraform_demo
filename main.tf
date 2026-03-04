# =============================================================================
# TERRAFORM DEMO - Infraestrutura como Código (IaC) na AWS
# =============================================================================
# Este arquivo define toda a infraestrutura necessária para provisionar
# uma instância EC2 na AWS, incluindo rede (VPC), sub-rede, gateway de
# internet e grupo de segurança.
#
# CONCEITO-CHAVE: Dependências Implícitas
# O Terraform analisa as referências entre recursos e determina
# automaticamente a ordem de criação. Não precisamos dizer "crie a VPC
# antes da sub-rede" — ele entende isso sozinho!
# =============================================================================

# -----------------------------------------------------------------------------
# PROVIDER - Configuração do provedor AWS
# -----------------------------------------------------------------------------
# O provider é o "plugin" que permite ao Terraform se comunicar com a API
# da AWS. Ao executar `terraform init`, este plugin será baixado.
# Pense nisso como o "npm install" ou "pip install" do mundo da infra.
# -----------------------------------------------------------------------------
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "terraform-demo"
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

# -----------------------------------------------------------------------------
# REDE - VPC (Virtual Private Cloud)
# -----------------------------------------------------------------------------
# A VPC é a rede virtual isolada onde nossos recursos serão criados.
# É como criar seu próprio "data center virtual" dentro da AWS.
# -----------------------------------------------------------------------------
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-vpc-${var.environment}"
  }
}

# -----------------------------------------------------------------------------
# REDE - Internet Gateway
# -----------------------------------------------------------------------------
# O Internet Gateway permite que recursos dentro da VPC se comuniquem
# com a internet. Sem ele, a instância EC2 ficaria isolada.
#
# DEPENDÊNCIA IMPLÍCITA: Referencia aws_vpc.main.id
# → Terraform sabe que precisa criar a VPC primeiro!
# -----------------------------------------------------------------------------
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-igw-${var.environment}"
  }
}

# -----------------------------------------------------------------------------
# REDE - Sub-rede Pública
# -----------------------------------------------------------------------------
# A sub-rede é uma subdivisão da VPC. Recursos aqui receberão IPs
# públicos automaticamente (map_public_ip_on_launch = true).
#
# DEPENDÊNCIA IMPLÍCITA: Referencia aws_vpc.main.id
# → Terraform cria a VPC antes da sub-rede automaticamente.
# -----------------------------------------------------------------------------
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.subnet_cidr
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-subnet-public-${var.environment}"
  }
}

# -----------------------------------------------------------------------------
# REDE - Tabela de Rotas
# -----------------------------------------------------------------------------
# Define como o tráfego de rede é direcionado. Aqui, todo tráfego
# (0.0.0.0/0) é enviado para o Internet Gateway.
#
# DEPENDÊNCIA IMPLÍCITA: Referencia aws_vpc.main.id E aws_internet_gateway.main.id
# → Terraform entende que ambos precisam existir antes desta tabela.
# -----------------------------------------------------------------------------
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "${var.project_name}-rt-public-${var.environment}"
  }
}

# Associa a tabela de rotas à sub-rede pública
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# -----------------------------------------------------------------------------
# SEGURANÇA - Security Group (Firewall)
# -----------------------------------------------------------------------------
# O Security Group age como um firewall virtual. Aqui permitimos:
# - SSH (porta 22) para acesso remoto
# - HTTP (porta 80) para servir web
# - Todo tráfego de saída (egress)
#
# DEPENDÊNCIA IMPLÍCITA: Referencia aws_vpc.main.id
# -----------------------------------------------------------------------------
resource "aws_security_group" "web" {
  name        = "${var.project_name}-sg-web-${var.environment}"
  description = "Security group para servidor web - permite SSH e HTTP"
  vpc_id      = aws_vpc.main.id

  # Regra de entrada: SSH
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  # Regra de entrada: HTTP
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Regra de saída: Permite todo tráfego
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-sg-web-${var.environment}"
  }
}

# -----------------------------------------------------------------------------
# DATA SOURCE - AMI do Amazon Linux 2023 (mais recente)
# -----------------------------------------------------------------------------
# Data sources permitem buscar informações dinâmicas da AWS.
# Aqui, buscamos a AMI mais recente do Amazon Linux 2023,
# evitando hardcoding de IDs que mudam entre regiões.
# -----------------------------------------------------------------------------
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# -----------------------------------------------------------------------------
# COMPUTE - Instância EC2
# -----------------------------------------------------------------------------
# Este é o recurso principal: um servidor virtual na AWS.
#
# DEPENDÊNCIAS IMPLÍCITAS (múltiplas!):
# - aws_subnet.public.id        → sub-rede precisa existir
# - aws_security_group.web.id   → security group precisa existir
# - data.aws_ami.amazon_linux   → AMI precisa ser consultada
#
# O Terraform constrói um GRAFO de dependências e resolve a ordem
# de criação automaticamente. Isso é muito poderoso!
#
# ╔═══════════════════════════════════════════════════════╗
# ║  FASE 4: Altere instance_type ou tags aqui para      ║
# ║  demonstrar como o Terraform detecta mudanças e      ║
# ║  atualiza apenas o necessário (in-place update).     ║
# ╚═══════════════════════════════════════════════════════╝
# -----------------------------------------------------------------------------
resource "aws_instance" "web" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.web.id]

  # Script de inicialização - instala e inicia um servidor web simples
  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
    echo "<h1>Terraform Demo - Ambiente: ${var.environment}</h1>" > /var/www/html/index.html
    echo "<p>Instance Type: ${var.instance_type}</p>" >> /var/www/html/index.html
    echo "<p>Criado com Infraestrutura como Código!</p>" >> /var/www/html/index.html
  EOF

  tags = {
    Name        = "${var.project_name}-ec2-${var.environment}"
    Role        = "webserver"
    Environment = var.environment
    # ---------------------------------------------------------------
    # FASE 4: Adicione ou altere tags aqui para demonstrar o update
    # Exemplo: Descomente a linha abaixo e rode plan + apply
    # Version = "2.0"
    # ---------------------------------------------------------------
  }
}
