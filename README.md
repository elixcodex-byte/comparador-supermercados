# Compra Clara — comparador de supermercados

Aplicación web personal para comparar productos, formatos y precios entre supermercados.

## Estado actual

Primera maqueta responsive con datos ficticios. El buscador ignora mayúsculas, minúsculas y acentos; la comparación de ejemplo calcula precio por unidad/kg/litro y señala el mínimo. Incluye una primera maqueta de formulario de alta.

**Los datos de demostración no son datos reales ni se guardan en Supabase todavía.** La conexión de datos y la importación del Excel se incorporarán después de validar la interfaz.

## Estructura de datos prevista

- `supermarkets`: supermercados.
- `categories`: categorías y subcategorías.
- `products`: producto genérico.
- `store_products`: variante por supermercado, marca, formato, precio habitual, un precio anterior y promoción temporal.

La base de datos Supabase se ha creado con RLS y acceso de escritura limitado a usuarios autenticados propietarios de sus registros.

## Desarrollo

La vista inicial es estática y no requiere instalación: abrir `index.html` en un navegador.
