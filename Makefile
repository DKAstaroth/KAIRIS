# Automatización de KAIRIS
.PHONY: run-backend run-mobile

# Inicia el backend
run-backend:
	cd backend && source Entorno/bin/activate && uvicorn app.main:app --reload

# Inicia el frontend
run-mobile:
	cd mobile_app && fvm flutter run -d linux