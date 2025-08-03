
resource "aws_key_pair" "chave" {
  key_name   = "Chave deploy"
  public_key = file("./SUA_CHAVE")
}

resource "aws_instance" "vm_public" {
  associate_public_ip_address = true
  ami                     = "AMI_SO" 
  instance_type           = "t2.micro"
  key_name                = aws_key_pair.chave.key_name
  subnet_id               = aws_subnet.minha_subnet_publica.id
  vpc_security_group_ids  = [aws_security_group.grupo_seguranca_publico.id]

 
  user_data = file("./script.sh")
  
  tags = {
    Name = "VM publica"
  }
}

resource "aws_instance" "vm_private" {
  associate_public_ip_address = true
  ami                     = "AMI_SO" 
  instance_type           = "t2.micro"
  key_name                = aws_key_pair.chave.key_name
  subnet_id               = aws_subnet.minha_subnet_privada.id
  vpc_security_group_ids  = [aws_security_group.grupo_seguranca_privado.id]

 
  user_data = file("./script.sh")
  
  tags = {
    Name = "VM privada"
  }
}