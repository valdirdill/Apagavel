import unittest

from raiz_quadrada import raiz_quadrada


class TestRaizQuadrada(unittest.TestCase):
    def test_numero_positivo(self) -> None:
        self.assertEqual(raiz_quadrada(25), 5)

    def test_zero(self) -> None:
        self.assertEqual(raiz_quadrada(0), 0)

    def test_numero_negativo(self) -> None:
        with self.assertRaises(ValueError):
            raiz_quadrada(-1)


if __name__ == "__main__":
    unittest.main()
