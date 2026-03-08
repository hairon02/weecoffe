# ☕ coffeWe

Aplicación de escritorio desarrollada en **C++ con Qt6**, siguiendo una arquitectura modular orientada a dominio y desarrollo guiado por pruebas (**TDD**).

El objetivo del proyecto es mantener una separación clara entre la lógica de negocio, la interfaz gráfica y las pruebas automatizadas, permitiendo escalabilidad y mantenimiento a largo plazo.

---

## 📐 Arquitectura del Proyecto

El proyecto está dividido en módulos independientes usando **CMake**:

```
coffeWe/
│
├── core/        → Lógica de negocio (Domain + Application)
├── desktop/     → Interfaz gráfica Qt Widgets (UI)
├── tests/       → Pruebas unitarias (TDD)
└── CMakeLists.txt
```

### 🔹 core/

Contiene toda la lógica del sistema.

Aquí **NO debe existir código Qt visual**.

Subdivisión recomendada:

```
core/
├── domain/        → Entidades y reglas de negocio puras
├── application/   → Casos de uso (services / use cases)
```

Ejemplos:

* Modelos de negocio
* Validaciones
* Reglas del sistema
* Casos de uso del CRUD

Este módulo puede probarse sin interfaz gráfica.

---

### 🔹 desktop/

Contiene la aplicación visual construida con Qt Widgets.

Responsabilidades:

* Ventanas
* Widgets
* Controladores UI
* Conexión entre eventos gráficos y casos de uso

La UI **consume** el módulo `core`, pero nunca al revés.

---

### 🔹 tests/

Proyecto dedicado a pruebas unitarias.

Objetivos:

* Validar reglas de negocio
* Implementar TDD
* Evitar regresiones

Las pruebas deben enfocarse principalmente en `core`.

---

## ⚙️ Requisitos

* Qt 6.5 o superior
* CMake ≥ 3.19
* Compilador compatible con C++17 o superior
* Ninja (recomendado)
* Linux / Windows / macOS

---

## 🚀 Configuración Inicial

### 1. Clonar repositorio

```bash
git clone https://github.com/usuario/coffeWe.git
cd coffeWe
```

### 2. Abrir en Qt Creator

Abrir el archivo:

```
CMakeLists.txt (raíz)
```

Qt Creator detectará automáticamente los targets:

* core
* desktop
* tests

---

### 3. Seleccionar Kit

Elegir un kit compatible con Qt6 (ejemplo):

```
Desktop Qt 6.x.x GCC 64-bit
```

---

### 4. Compilar

```
Build → Build Project
```

---

### 5. Ejecutar

Seleccionar la configuración de ejecución:

```
desktop
```

y ejecutar:

```
Ctrl + R
```

---

## 🧪 Filosofía de Desarrollo

El proyecto sigue:

* Arquitectura por capas
* Separación UI / Dominio
* Test Driven Development (TDD)
* Bajo acoplamiento
*✅ Alta mantenibilidad

Flujo recomendado:

1. Crear test
2. Fallar test
3. Implementar lógica mínima
4. Refactorizar
5. Conectar UI

---

## 📌 Convenciones

* `core` nunca depende de `desktop`
* La UI no contiene lógica de negocio
* Cada nueva funcionalidad inicia con tests
* Archivos nuevos deben agregarse vía Qt Creator

---

## 🔮 Futuro del Proyecto

* Persistencia con SQLite
* Arquitectura basada en casos de uso
* Automatización de pruebas
* CI/CD
* Empaquetado multiplataforma

---

#
