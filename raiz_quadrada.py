import math


def raiz_quadrada(numero: float) -> float:
    """Retorna a raiz quadrada de um número não negativo."""
    if numero < 0:
        raise ValueError("Não é possível calcular raiz quadrada de número negativo.")
    return math.sqrt(numero)
