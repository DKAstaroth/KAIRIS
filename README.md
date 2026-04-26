# 🗡️ KAIRIS

KAIRIS es un MVP para gestión de recursos y perfiles de usuario. Este repositorio contiene tanto el Backend (API) como el Frontend (App Móvil).

## 🛠️ Stack Tecnológico
* **Frontend:** Flutter (v3.41.7 gestionado con FVM)
* **Backend:** Python, FastAPI, SQLAlchemy
* **Automatización:** Make

---

## Guía de Instalación Rápida

Para levantar este proyecto en un PC nuevo desde cero, sigue estos pasos:

### 1. Requisitos Previos
Asegúrate de que tu sistema (Linux, macOS o Windows WSL) tenga instalado:
* **Git:** Para clonar el código.
* **Python 3.10+:** Para levantar la API.
* **FVM:** Para gestionar la versión exacta de Flutter.
* **Make:** Para ejecutar nuestros scripts de automatización.

### 2. El Procedimiento Paso a Paso

**1. Clonar el repositorio:**
```bash
git clone [https://github.com/DKAstaroth/KAIRIS.git](https://github.com/DKAstaroth/KAIRIS.git)
```
cd KAIRIS

2. Configurar el Backend:
```bash

cd backend
python3 -m venv Entorno
source Entorno/bin/activate
pip install -r requirements.txt
cd ..
```
3. Configurar el Frontend:
```bash

cd mobile_app
fvm use
fvm flutter pub get
cd ..
```
3. Ejecución del Proyecto

Gracias a nuestro Makefile, levantar el entorno es inmediato. Abre dos terminales en la raíz del proyecto y ejecuta:

Terminal 1 (Levanta la API):
```bash

make run-backend
```
Terminal 2 (Levanta la App Móvil):
```bash

make run-mobile
```
