#!/bin/bash

# Nom de l'image Docker et du conteneur
IMAGE_NAME="ur-moveit:local"
CONTAINER_NAME="ur_ros2"
HOST_SHARE_DIR="$HOME/ur_docker/share"
TERMINATOR_CONFIG="/tmp/ur_ros_layout_$(id -u).config"
# Chemin vers le Dockerfile
DOCKER_DIR="$HOME/ur_docker"

# Supprimer l'ancienne config pour forcer la régénération
rm -f "$TERMINATOR_CONFIG"

# --- Nettoyage initial et fonctions ---
function cleanup {
    echo ""
    echo "--- 7. Nettoyage et arrêt ---"
    
    # Tuer tous les processus Terminator liés
    pkill -f "terminator.*$TERMINATOR_CONFIG" 2>/dev/null
    
    # On arrête le conteneur pour libérer les ressources, mais on ne le SUPPRIME PAS
    if docker ps -q -f name="$CONTAINER_NAME" > /dev/null; then
        echo "Arrêt du conteneur $CONTAINER_NAME (Persistance conservée)..."
        docker stop "$CONTAINER_NAME" > /dev/null
    fi
    
    # Révoquer l'accès X11
    xhost -local:docker
    
    # Nettoyer le fichier de configuration Terminator
    rm -f "$TERMINATOR_CONFIG"
    
    echo "Fermeture terminée. Tes modifications système et fichiers sont sauvegardés."
}

# Piéger la sortie pour s'assurer que le nettoyage est toujours effectué
trap cleanup EXIT

# Vérification et création du répertoire de partage
mkdir -p "$HOST_SHARE_DIR"

echo "--- 1. Activation de l'accès X11 pour Docker (Graphique) ---"
xhost +local:docker
echo ""

# --- 2. Gestion de la persistance (Start vs Run) ---
if [[ "$(docker images -q $IMAGE_NAME 2> /dev/null)" == "" ]]; then
    echo "--- 2a. L'image $IMAGE_NAME n'existe pas. Construction en cours... ---"
    
    if [ -d "$DOCKER_DIR" ]; then
        cd "$DOCKER_DIR"
        docker build \
          --build-arg USER_ID=$(id -u) \
          --build-arg GROUP_ID=$(id -g) \
          --no-cache -t "$IMAGE_NAME" .
        
        if [ $? -ne 0 ]; then
            echo "Erreur lors du build de l'image. Arrêt du script."
            exit 1
        fi
        cd - > /dev/null # Retour au dossier précédent
    else
        echo "Erreur : Le dossier $DOCKER_DIR est introuvable. Impossible de build."
        exit 1
    fi
else
    echo "--- 2a. Image $IMAGE_NAME trouvée. ---"
fi

if [ "$(docker ps -aq -f name=$CONTAINER_NAME)" ]; then
    echo "--- 2. Le conteneur existe déjà. Réveil en cours... ---"
    docker start "$CONTAINER_NAME" > /dev/null
else
    echo "--- 2. Premier lancement : Création du conteneur $CONTAINER_NAME ---"
    docker run -d \
        --name "$CONTAINER_NAME" \
        --user ur \
        --ipc=host --network=host \
        -e DISPLAY="$DISPLAY" \
        -e QT_QPA_PLATFORM=xcb \
        -v /tmp/.X11-unix:/tmp/.X11-unix:rw \
        -v "$HOST_SHARE_DIR:/home/ur/share:rw" \
        -p 10000:10000 \
        "$IMAGE_NAME" tail -f /dev/null
fi

if [ $? -ne 0 ]; then
    echo "Erreur lors de la gestion du conteneur. Arrêt."
    exit 1
fi

echo "Conteneur prêt. Attente de 2 secondes..."
sleep 2

# --- 3. Construction des commandes pour les terminaux (docker exec) ---

CMD1="docker exec -it $CONTAINER_NAME bash -i -c 'source /opt/ros/humble/setup.bash; source /home/ur/ros2_ws/install/setup.bash; bash'"
CMD2="docker exec -it $CONTAINER_NAME bash -i -c 'source /opt/ros/humble/setup.bash; source /home/ur/ros2_ws/install/setup.bash; bash'"
CMD3="docker exec -it $CONTAINER_NAME bash -i -c 'source /opt/ros/humble/setup.bash; source /home/ur/ros2_ws/install/setup.bash; bash'"
CMD4="docker exec -it $CONTAINER_NAME bash -i -c 'source /opt/ros/humble/setup.bash; source /home/ur/ros2_ws/install/setup.bash; bash'"

CMD5="docker exec -it $CONTAINER_NAME bash -i -c 'source /opt/ros/humble/setup.bash; source /home/ur/ros2_ws/install/setup.bash;  bash'"
CMD6="docker exec -it $CONTAINER_NAME bash -i -c 'source /opt/ros/humble/setup.bash; source /home/ur/ros2_ws/install/setup.bash;  bash'"
CMD7="docker exec -it $CONTAINER_NAME bash -i -c 'source /opt/ros/humble/setup.bash; source /home/ur/ros2_ws/install/setup.bash;  bash'"
CMD8="docker exec -it $CONTAINER_NAME bash -i -c 'source /opt/ros/humble/setup.bash; source /home/ur/ros2_ws/install/setup.bash;  bash'"

# --- 4. Création du fichier de configuration Terminator ---
echo "Création du fichier de configuration: $TERMINATOR_CONFIG"

cat > "$TERMINATOR_CONFIG" <<EOF
[global_config]
  suppress_multiple_term_dialog = True
[profiles]
  [[default]]
    scrollback_infinite = True
[layouts]
  [[default]]
    [[[window0]]]
      type = Window
      parent = ""
    [[[child1]]]
      type = HPaned
      parent = window0
      ratio = 0.5
    [[[child2]]]
      type = VPaned
      parent = child1
      ratio = 0.25
    [[[terminal3]]]
      type = Terminal
      parent = child2
      profile = default
      command = PLACEHOLDER_CMD1
    [[[child4]]]
      type = VPaned
      parent = child2
      ratio = 0.333
    [[[terminal5]]]
      type = Terminal
      parent = child4
      profile = default
      command = PLACEHOLDER_CMD2
    [[[child6]]]
      type = VPaned
      parent = child4
      ratio = 0.5
    [[[terminal7]]]
      type = Terminal
      parent = child6
      profile = default
      command = PLACEHOLDER_CMD3
    [[[terminal8]]]
      type = Terminal
      parent = child6
      profile = default
      command = PLACEHOLDER_CMD4
    [[[child9]]]
      type = VPaned
      parent = child1
      ratio = 0.25
    [[[terminal10]]]
      type = Terminal
      parent = child9
      profile = default
      command = PLACEHOLDER_CMD5
    [[[child11]]]
      type = VPaned
      parent = child9
      ratio = 0.333
    [[[terminal12]]]
      type = Terminal
      parent = child11
      profile = default
      command = PLACEHOLDER_CMD6
    [[[child13]]]
      type = VPaned
      parent = child11
      ratio = 0.5
    [[[terminal14]]]
      type = Terminal
      parent = child13
      profile = default
      command = PLACEHOLDER_CMD7
    [[[terminal15]]]
      type = Terminal
      parent = child13
      profile = default
      command = PLACEHOLDER_CMD8
EOF

# Vérifier que le fichier a été créé
if [ ! -f "$TERMINATOR_CONFIG" ]; then
    echo "ERREUR: Le fichier de configuration n'a pas été créé!"
    exit 1
fi

echo "Fichier de configuration créé avec succès."

# Remplacement des placeholders (échapper les caractères spéciaux)
echo "Remplacement des commandes dans la configuration..."
sed -i "s|PLACEHOLDER_CMD1|\"$CMD1\"|g" "$TERMINATOR_CONFIG"
sed -i "s|PLACEHOLDER_CMD2|\"$CMD2\"|g" "$TERMINATOR_CONFIG"
sed -i "s|PLACEHOLDER_CMD3|\"$CMD3\"|g" "$TERMINATOR_CONFIG"
sed -i "s|PLACEHOLDER_CMD4|\"$CMD4\"|g" "$TERMINATOR_CONFIG"
sed -i "s|PLACEHOLDER_CMD5|\"$CMD5\"|g" "$TERMINATOR_CONFIG"
sed -i "s|PLACEHOLDER_CMD6|\"$CMD6\"|g" "$TERMINATOR_CONFIG"
sed -i "s|PLACEHOLDER_CMD7|\"$CMD7\"|g" "$TERMINATOR_CONFIG"
sed -i "s|PLACEHOLDER_CMD8|\"$CMD8\"|g" "$TERMINATOR_CONFIG"

echo "Configuration terminée. Contenu:"
head -20 "$TERMINATOR_CONFIG"

# --- 5. Lancement de Terminator ---
echo "--- 5. Lancement de Terminator (8 terminaux persistants) ---"
terminator --new-tab --config="$TERMINATOR_CONFIG" --layout=default 2>/dev/null &
TERMINATOR_PID=$!

echo ""
echo "--- 6. Orchestration terminée ---"
echo "Appuie sur [ENTRÉE] ici pour arrêter proprement les terminaux et le conteneur."
read

# Tuer Terminator
if [ ! -z "$TERMINATOR_PID" ]; then
    kill $TERMINATOR_PID 2>/dev/null
fi