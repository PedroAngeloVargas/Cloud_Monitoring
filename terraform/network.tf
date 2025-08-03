
resource "aws_vpc" "minha_vpc" {
  cidr_block = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support = true

  tags = {
    Name = "vpc"
  }
}


resource "aws_eip" "ip" {
  domain = "vpc"

  tags = {
    Name = "IP_Elastico"
  }
}


resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.minha_vpc.id

  tags = {
    Name = "Internet_Gateway"
  }

}


resource "aws_nat_gateway" "meu_nat" {
  allocation_id = aws_eip.ip.id
  subnet_id     = aws_subnet.minha_subnet_publica.id


  depends_on = [aws_internet_gateway.igw]

  tags = {
    Name = "NAT"
  }

}


resource "aws_subnet" "minha_subnet_publica" {
  vpc_id     = aws_vpc.minha_vpc.id
  cidr_block = "10.0.0.0/24"
  availability_zone = "us-east-1a"

  map_public_ip_on_launch = true

  tags = {
    Name = "subnet_publica"
  }

}

resource "aws_subnet" "minha_subnet_privada"{
  vpc_id     = aws_vpc.minha_vpc.id
  cidr_block = "10.0.100.0/24"
  availability_zone = "us-east-1a"


  tags = {
    Name = "subnet_privada"
  }
}

resource "aws_route_table" "tabela_rotas_publica" {
  vpc_id = aws_vpc.minha_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }


  tags = {
    Name = "Tabelo_Rotas_Publica"
  }
}

resource "aws_route_table" "tabela_rotas_privada" {
  vpc_id = aws_vpc.minha_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.meu_nat.id
  }


  tags = {
    Name = "Tabelo_Rotas_Privada"
  }
}


resource "aws_route_table_association" "publica_associacao" {
  subnet_id      = aws_subnet.minha_subnet_publica.id
  route_table_id = aws_route_table.tabela_rotas_publica.id
}

resource "aws_route_table_association" "privada_associacao" {
    subnet_id = aws_subnet.minha_subnet_privada.id
    route_table_id = aws_route_table.tabela_rotas_privada.id
}

resource "aws_security_group" "grupo_seguranca_publico" {
  name        = "acesso-servidores-web"
  description = "Liberada porta 80 para web e 22 para acesso SSH restrito"
  vpc_id      = aws_vpc.minha_vpc.id 

  ingress {
    description      = "HTTP"
    from_port        = 80
    to_port          = 80
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
  }

  ingress {
    description      = "HTTPS"
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
  }

  ingress {
    description      = "SSH apenas para meu IP"
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    cidr_blocks      = ["SEU_IP/32"] 
  }

  ingress {
    description      = "Prometheus"
    from_port        = 9090
    to_port          = 9090
    protocol         = "tcp"
    cidr_blocks      = ["SEU_IP/32"] 
  }

  ingress {
    description      = "Grafana"
    from_port        = 3000
    to_port          = 3000
    protocol         = "tcp"
    cidr_blocks      = ["SEU_IP/32"] 
  }

  ingress {
    description      = "Dbeaver"
    from_port        = 8978
    to_port          = 8978
    protocol         = "tcp"
    cidr_blocks      = ["SEU_IP/32"] 
  }

  ingress {
    description      = "Mysql-Exporter"
    from_port        = 9104
    to_port          = 9104
    protocol         = "tcp"
    cidr_blocks      = ["SEU_IP/32"] 
  }

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1" 
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name = "Security_Group_Acesso_Web"
  }
}

resource "aws_security_group" "grupo_seguranca_privado" {
  name        = "Vm-privada-sg"
  description = "Banco de dados da aplicacao-web"
  vpc_id      = aws_vpc.minha_vpc.id 


  ingress {
    description      = "SSH apenas para meu IP"
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    security_groups = [aws_security_group.grupo_seguranca_publico.id]
  }

  ingress {
    description = "MySQL"
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    security_groups = [aws_security_group.grupo_seguranca_publico.id]
  }

  ingress {
    description = "Mysql-Exporter"
    from_port   = 9104
    to_port     = 9104
    protocol    = "tcp"
    security_groups = [aws_security_group.grupo_seguranca_publico.id]
  }

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1" 
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name = "Security_Group_Acesso_Privado"
  }
}