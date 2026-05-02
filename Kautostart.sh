#!/bin/bash

AUTOSTART_DIR="$HOME/.config/autostart"
mkdir -p "$AUTOSTART_DIR"

show_menu() {
    echo "--- GESTOR DE INICIALIZAÇÃO AUTOMATICA ---"
    echo "1)➕ Adicionar novo aplicativo"
    echo "2)📂 Listar / Remover aplicativos existentes"
    echo "3)🚪 Sair"
    read -p "Escolha uma opção: " OPT
}

add_app() {
    echo ""
    read -p "Digite o nome do aplicativo (ex: steam): " APP_NAME
    FILE_NAME=$(echo "$APP_NAME" | tr -d ' ' | tr '[:upper:]' '[:lower:]')

    read -p "Tempo de atraso em segundos (0 para imediato): " SECONDS
    read -p "Cole o comando de execução (Exec): " APP_EXEC

    if [ "$SECONDS" -eq "0" ] || [ -z "$SECONDS" ]; then
        FINAL_EXEC="$APP_EXEC"
    else
        # Usamos aspas simples para proteger o comando interno
        FINAL_EXEC="sh -c \"sleep $SECONDS; $APP_EXEC\""
    fi

    cat <<EOF > "$AUTOSTART_DIR/$FILE_NAME.desktop"
[Desktop Entry]
Type=Application
Name=$APP_NAME
Exec=$FINAL_EXEC
Terminal=false
X-GNOME-Autostart-enabled=true
EOF

    chmod +x "$AUTOSTART_DIR/$FILE_NAME.desktop"
    echo "✅ Sucesso: $FILE_NAME.desktop criado!"
    echo ""
}

list_remove_apps() {
    echo ""
    echo "--- Aplicativos na inicialização do usuário ---"
    files=("$AUTOSTART_DIR"/*.desktop)
    
    if [ ! -e "${files[0]}" ]; then
        echo "Nenhum arquivo encontrado."
        return
    fi

    # Lista os arquivos com números
    i=1
    for file in "${files[@]}"; do
        filename=$(basename "$file")
        echo "$i) $filename"
        ((i++))
    done
    echo "0) Voltar"

    read -p "Digite o número para DELETAR (ou 0 para cancelar): " DEL_OPT

    if [ "$DEL_OPT" -gt 0 ] && [ "$DEL_OPT" -lt "$i" ]; then
        TARGET="${files[$((DEL_OPT-1))]}"
        rm "$TARGET"
        echo "🗑️  Arquivo $(basename "$TARGET") removido com sucesso!"
    else
        echo "Operação cancelada."
    fi
    echo ""
}

# Loop principal
while true; do
    show_menu
    case $OPT in
        1) add_app ;;
        2) list_remove_apps ;;
        3) exit 0 ;;
        *) echo "Opção inválida!" ;;
    esac
done
