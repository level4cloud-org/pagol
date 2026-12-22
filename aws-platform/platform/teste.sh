#!/bin/bash

# Extrair linhas contendo 'export' do README.md e formatá-las
exports=$(grep "export" README.md | sed 's/.*export \([^ ]*\)=\([^`]*\).*/\1: \2/')

# Imprimir as exports formatadas com números
echo "Selecione uma opção:"
echo "$exports" | cat -n

# Pedir ao usuário para selecionar uma opção
read -p "Digite o número da opção desejada: " option

# Validar a entrada do usuário
if ! [[ "$option" =~ ^[0-9]+$ ]]; then
    echo "Entrada inválida. Por favor, digite um número."
    exit 1
fi

# Obter a export selecionada
selected_export=$(echo "$exports" | sed -n "${option}p" | cut -d: -f2-)

# Exportar a variável WORKSPACE
export WORKSPACE="$selected_export"

# Imprimir a export selecionada
echo "Você selecionou:"
echo "$selected_export"
