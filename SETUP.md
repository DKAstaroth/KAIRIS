Guía de Configuración KAIRIS
    Backend

        Crear entorno: python3 -m venv Entorno

        Activar: source Entorno/bin/activate

        Instalar deps: pip install -r requirements.txt

        Ejecutar: uvicorn app.main:app --reload

    Mobile (Flutter)

        Usar SDK: fvm use 3.41.7

        Get deps: fvm flutter pub get

        Ejecutar: fvm flutter run -d linux