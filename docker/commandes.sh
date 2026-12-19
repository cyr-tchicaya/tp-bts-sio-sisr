# TP Déploiement d'un service Docker – commandes utilisées
# Environnement : Debian 12 (bookworm)
# <utilisateur> et <IP_HOTE> sont à remplacer par les valeurs de votre machine.
# Ce fichier est un mémo : les commandes sont à lancer une par une, pas comme un script.

# ---------- 1. Installation de Docker (en root) ----------
apt-get remove docker docker-engine docker.io
apt-get update
apt-get install ca-certificates curl gnupg

install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian $(. /etc/os-release && echo $VERSION_CODENAME) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
apt-get update

apt-get install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
systemctl status docker

# Utiliser Docker sans sudo (donne en pratique les droits root)
gpasswd -a <utilisateur> docker

# ---------- 2. Vérification ----------
docker version
docker run --rm hello-world

# ---------- 3. Images ----------
docker search ubuntu
docker pull ubuntu
docker pull ubuntu:lunar
docker images
docker rmi hello-world

# ---------- 4. Conteneurs ----------
docker run ubuntu
docker ps
docker ps -a
docker rm <nom_du_conteneur>

docker run --name servDebian -it debian   # Ctrl+P puis Ctrl+Q pour sortir sans arrêter
docker top servDebian

# Installation de SSH dans le conteneur (environnement de test uniquement)
docker attach servDebian
apt update && apt install openssh-server
passwd
sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config
exit

docker start servDebian

# ---------- 5. Image personnalisée ----------
docker commit servDebian tchicaya/debian:ssh
docker save tchicaya/debian:ssh > serv_debian-ssh.tar
docker rmi tchicaya/debian:ssh
docker load -i serv_debian-ssh.tar

# ---------- 6. Rendre le service SSH accessible ----------
docker stop servDebian && docker rm servDebian
ip a   # repérer l'interface docker0 et l'adresse de l'hôte
docker run -d -p <IP_HOTE>:2222:22 --name servSSH tchicaya/debian:ssh bash -c "mkdir -p /run/sshd && /usr/sbin/sshd -D"
ssh -p 2222 root@<IP_HOTE>

# ---------- 7. Volumes ----------
docker volume create public-html
docker volume ls
docker volume inspect public-html

docker run --name servWeb -d -v public-html:/usr/share/nginx/html -p <IP_HOTE>:8080:80 nginx:alpine
curl http://<IP_HOTE>:8080

docker stop servWeb && docker rm servWeb
docker volume rm public-html
