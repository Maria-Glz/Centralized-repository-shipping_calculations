
#!/usr/bin/env bash
# Calculadora de Interés Simple
# Fórmula: I = P * r * t, donde r es la tasa en formato decimal (por ejemplo, 8% -> 0.08)
# Monto total: A = P + I
# 
# Uso:
#  - Interactivo: ejecutar sin argumentos y seguir los prompts.
#  - Por argumentos: ./simple-interest.sh -p <capital> -r <tasa_%> -t <tiempo>
#     Ejemplo: ./simple-interest.sh -p 15000 -r 7.5 -t 3
#
# Notas:
#  - La tasa se ingresa en porcentaje (p.ej., 7.5 para 7.5%).
#  - Se admite punto decimal.
#  - Validación básica de entrada.

set -euo pipefail

# Mostrar ayuda
show_help() {
  cat <<'EOF'
Calculadora de interés simple

Uso:
  ./simple-interest.sh                 # modo interactivo
  ./simple-interest.sh -p P -r R -t T  # modo por argumentos

Opciones:
  -p, --principal   Capital (P)
  -r, --rate        Tasa de interés en % (R), ej. 8 o 7.5
  -t, --time        Período de tiempo (T) en años (o unidad que definas)
  -h, --help        Mostrar esta ayuda

Fórmulas:
  Interés (I) = P * (R/100) * T
  Monto  (A) = P + I
EOF
}

# Verificación de número (entero o decimal)
is_number() {
  [[ ${1:-} =~ ^-?[0-9]+([.][0-9]+)?$ ]]
}

principal=""
rate=""
time=""

# Parseo de argumentos
if [[ ${#} -gt 0 ]]; then
  while [[ ${#} -gt 0 ]]; do
    case ${1} in
      -p|--principal)
        principal=${2:-}; shift 2 ;;
      -r|--rate)
        rate=${2:-}; shift 2 ;;
      -t|--time)
        time=${2:-}; shift 2 ;;
      -h|--help)
        show_help; exit 0 ;;
      *)
        echo "[ERROR] Opción desconocida: ${1}" >&2
        show_help
        exit 1 ;;
    esac
  done
fi

# Si no se proporcionaron argumentos, pedir datos de forma interactiva
if [[ -z "$principal" ]]; then
  read -r -p "Ingresa el capital (P): " principal
fi
if [[ -z "$rate" ]]; then
  read -r -p "Ingresa la tasa de interés en % (R): " rate
fi
if [[ -z "$time" ]]; then
  read -r -p "Ingresa el período de tiempo (T): " time
fi

# Validaciones
for var_name in principal rate time; do
  val=${!var_name}
  if [[ -z "$val" ]]; then
    echo "[ERROR] El valor de $var_name no puede estar vacío." >&2
    exit 1
  fi
  if ! is_number "$val"; then
    echo "[ERROR] "$var_name" debe ser un número (se admite decimal). Valor recibido: $val" >&2
    exit 1
  fi
  # No negativo para P y T
  if [[ "$var_name" == "principal" || "$var_name" == "time" ]]; then
    awk -v x="$val" 'BEGIN{ if (x < 0) exit 1 }' || { echo "[ERROR] $var_name no puede ser negativo." >&2; exit 1; }
  fi
  # Tasa puede ser negativa si representas descuentos, pero usualmente no. Advertimos.
  if [[ "$var_name" == "rate" ]]; then
    if awk -v x="$val" 'BEGIN{ exit (x < 0) ? 0 : 1 }'; then
      echo "[ADVERTENCIA] La tasa es negativa. Continuando..." >&2
    fi
  fi
done

# Cálculos con awk para soportar decimales
result=$(awk -v P="$principal" -v R="$rate" -v T="$time" '
  BEGIN {
    r = R / 100.0;             # convertir % a decimal
    I = P * r * T;             # interés
    A = P + I;                 # monto total
    # Imprimir con hasta 2 decimales sin formato científico
    printf("Interés (I): %.2f\n", I);
    printf("Monto total (A): %.2f\n", A);
  }
')

# Imprimir resumen
printf "\nResumen de entrada:\n"
printf "  Capital (P): %s\n" "$principal"
printf "  Tasa   (R): %s%%\n" "$rate"
printf "  Tiempo (T): %s\n" "$time"
printf "\nResultados:\n%s\n" "$result"
