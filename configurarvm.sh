# !/bin/bash

# ============================================================
# Script de configuração da VM - Challenge FIAP 2026
# Instala Docker, clona repositório e sobe os containers
# ============================================================

RESOURCE_GROUP="rg-clyvo"
VM_NAME="vm-docker"

echo "=========================================="
echo " Abrindo porta 8080 (API)..."
echo "=========================================="
az vm open-port \
  --resource-group $RESOURCE_GROUP \
  --name $VM_NAME \
  --port 8080 \
  --priority 110

az vm open-port \
  --resource-group $RESOURCE_GROUP \
  --name $VM_NAME \
  --port 1521 \
  --priority 120

echo "=========================================="
echo " Instalando Docker e ferramentas na VM..."
echo "=========================================="
az vm run-command invoke \
  --resource-group $RESOURCE_GROUP \
  --name $VM_NAME \
  --command-id RunShellScript \
  --scripts "
    # Atualiza pacotes
    apt-get update -y

    # Instala ferramentas necessárias
    apt-get install -y git nano curl wget unzip

    # Instala Docker
    curl -fsSL https://get.docker.com -o get-docker.sh
    sh get-docker.sh

    # Instala Docker Compose
    curl -L 'https://github.com/docker/compose/releases/latest/download/docker-compose-linux-x86_64' -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose

    # Adiciona usuário ao grupo docker (roda sem sudo)
    usermod -aG docker admrodrigo

    # Verifica instalação
    docker --version
    docker-compose --version

    echo 'Docker instalado com sucesso!'

    # Cria pasta do projeto
    mkdir -p /home/admrodrigo/app

    # Clona o repositório
    git clone https://github.com/Bruno-A-Z/JAVA-CHALLENGE-FIAP-2026.git /home/admrodrigo/app

    # Ajusta permissões
    chown -R admrodrigo:admrodrigo /home/admrodrigo/app

    echo 'Repositório clonado com sucesso!'

    # Entra na pasta do projeto e sobe os containers em background
    cd /home/admrodrigo/app/challengeClyvo
    docker-compose up -d --build

    echo 'Containers subindo em background!'
  "

echo "=========================================="
echo " Obtendo IP público da VM..."
echo "=========================================="
PUBLIC_IP=$(az vm show \
  --resource-group $RESOURCE_GROUP \
  --name $VM_NAME \
  --show-details \
  --query publicIps \
  --output tsv)

echo ""
echo "=========================================="
echo " Configuração concluída!"
echo " IP Público: $PUBLIC_IP"
echo ""
echo " Acesse a API em:"
echo " http://$PUBLIC_IP:8080/tutor"
echo ""
echo " Acesse o Swagger em:"
echo " http://$PUBLIC_IP:8080/swagger-ui.html"
echo "=========================================="
 