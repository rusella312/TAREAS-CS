# ⚠️ Limitaciones de JSONPlaceholder - IMPORTANTE LEER

## 🎯 Comportamiento Actual de la App (CORRECTO)

### ✅ Lo que SÍ funciona:
1. **Crear tarea** - Se envía POST y se obtiene respuesta con ID 101
2. **Ver en lista** - La tarea aparece inmediatamente con icono verde
3. **Persistencia durante sesión** - La tarea permanece mientras no recargas

### ❌ Limitaciones (Por diseño de JSONPlaceholder):

#### 1. **Al recargar la app se pierde la tarea**
**¿Por qué?**
- JSONPlaceholder es una API "fake" - NO guarda datos realmente
- Solo simula guardar y devuelve ID 101
- Al recargar, solo trae las 10 tareas reales del servidor (ID 1-10)

#### 2. **Al hacer clic en tarea 101 da "Resource not found"**
**¿Por qué?**
- La tarea con ID 101 NO existe en el servidor
- Solo existió momentáneamente en la respuesta POST
- GET /posts/101 → 404 Not Found ❌

---

## 🔧 Soluciones Posibles

### Opción 1: ✅ **Usar Caché Persistente (Recomendado)**
Guardar tareas creadas localmente en almacenamiento persistente:

**Ventajas:**
- Las tareas creadas permanecen después de recargar
- Click en tarea 101 funciona
- Experiencia de usuario completa

**Implementación:**
- Usar `shared_preferences` o `hive` para guardar localmente
- Al cargar, combinar tareas locales + tareas de API

### Opción 2: ⚡ **Usar MockAPI o Backend Real**
Cambiar de JSONPlaceholder a un servicio que sí persista datos:

**Opciones:**
- [MockAPI.io](https://mockapi.io) - API fake que sí guarda datos
- [JSONBin.io](https://jsonbin.io) - Almacenamiento JSON simple
- Backend propio (Firebase, Supabase, etc.)

### Opción 3: 📱 **Solo Modo Demo (Actual)**
Mantener la funcionalidad actual con advertencia clara:

**Características:**
- Muestra cómo funciona POST/GET
- Ideal para aprender HTTP requests
- Usuario entiende que es demo

---

## 🎓 Propósito Educativo Cumplido

Esta app fue diseñada para **aprender**:
- ✅ Cómo hacer POST requests
- ✅ Cómo hacer GET requests
- ✅ Manejo de errores 404
- ✅ Estados de carga
- ✅ Clean Architecture

**JSONPlaceholder es perfecto** para esto porque:
- No requiere configuración
- Respuestas realistas
- Endpoints estándar REST
- Gratis y siempre disponible

---

## 💡 Recomendación Inmediata

### Para Práctica/Aprendizaje:
**Mantener como está** ✅
- Explica claramente que es una app de demostración
- Las tareas con ID > 100 son "locales"
- Agregar banner: "Modo Demo - Datos no persistentes"

### Para Producción:
**Implementar Opción 1** (Caché Persistente) 🚀
Agregar estas dependencias:

```yaml
dependencies:
  shared_preferences: ^2.2.2
  # o
  hive: ^2.2.3
  hive_flutter: ^1.1.0
```

---

## 📋 Estado Actual vs. Esperado

| Característica | Estado Actual | Con Caché Persistente |
|---------------|---------------|----------------------|
| Crear tarea | ✅ Funciona | ✅ Funciona |
| Ver en lista | ✅ Funciona | ✅ Funciona |
| Persistencia | ❌ Se pierde al recargar | ✅ Permanece |
| Ver detalles tarea 101 | ❌ 404 Error | ✅ Funciona |
| Click en tareas API (1-10) | ✅ Funciona | ✅ Funciona |

---

## 🎯 ¿Qué quieres hacer?

### A. Mantener actual (Demo/Aprendizaje)
- Agregar banner "Modo Demo"
- Documentar limitaciones
- Ideal para mostrar cómo funciona HTTP

### B. Implementar persistencia local
- Instalar `shared_preferences`
- Guardar tareas creadas localmente
- Experiencia completa

### C. Cambiar a backend real
- Configurar MockAPI.io
- Datos persisten en servidor
- Más realista

---

**¿Cuál opción prefieres que implemente?**
