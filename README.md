# Apagavel

## Exportar certificado e chave privada de um PFX

Use o trecho abaixo para carregar um arquivo PFX e salvar o certificado
(`.crt.pem`) e a chave privada (`.key`) em arquivos separados:

```pascal
VACBrOpenSSLUtils.LoadPFXFromFile(VArqPfx, VSenhaCert);
VWSL.Text := VACBrOpenSSLUtils.CertificateAsString;
VWSL.SaveToFile(VArqCrtPem);
VWSL.Text := VACBrOpenSSLUtils.PrivateKeyAsString;
VWSL.SaveToFile(VArqKey);
```
