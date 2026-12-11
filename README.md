# SistemaControlIngresos

## Configuracion

No guardes claves ni credenciales en archivos versionados. Configura estas variables
de entorno en el equipo o servicio donde se ejecuta la API:

- `Token__Secret`: clave aleatoria de al menos 32 bytes para firmar tokens.
- `ConnectionStrings__SqlServer`: cadena de conexion a MySQL.

La API no inicia el servicio de tokens si `Token__Secret` falta o es demasiado corta.
