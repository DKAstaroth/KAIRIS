from fastapi import FastAPI, Depends, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
from pydantic import BaseModel
import random
from contextlib import asynccontextmanager 
from apscheduler.schedulers.background import BackgroundScheduler 

from . import models, database

models.Base.metadata.create_all(bind=database.engine)

# =====================================================================
# EL AUDITOR DE MEDIANOCHE (ACTUALIZADO CON ARQUETIPOS)
# =====================================================================
def midnight_auditor():
    db = database.SessionLocal()
    try:
        user = db.query(models.UserDB).first()
        if not user: return 
        
        pending_habits = db.query(models.QuestDB).filter(
            models.QuestDB.completed == False,
            models.QuestDB.quest_type == "HABIT",
            models.QuestDB.is_archived == False
        ).all()
        
        total_damage = 0
        for habit in pending_habits:
            # LÓGICA DE CLASE: El Guerrero resiste más el castigo
            if user.archetype == "WARRIOR":
                if habit.difficulty == "HARD": total_damage += 10 # En vez de 15
                elif habit.difficulty == "MEDIUM": total_damage += 5 # En vez de 10
                else: total_damage += 2 # En vez de 5
            else: # MAGO (Recibe daño completo)
                if habit.difficulty == "HARD": total_damage += 15
                elif habit.difficulty == "MEDIUM": total_damage += 10
                else: total_damage += 5 
            
        if total_damage > 0:
            user.current_hp -= total_damage
            if user.current_hp <= 0:
                user.current_xp = int(user.current_xp * 0.5)
                user.current_hp = user.max_hp

        habits = db.query(models.QuestDB).filter(models.QuestDB.quest_type == "HABIT").all()
        for habit in habits:
            habit.completed = False 
            
        db.commit()
    except Exception as e:
        print(f"ERROR EN AUDITORÍA: {e}")
    finally:
        db.close()

@asynccontextmanager
async def lifespan(app: FastAPI):
    scheduler = BackgroundScheduler()
    scheduler.add_job(midnight_auditor, 'cron', hour=23, minute=59)
    scheduler.start()
    yield 
    scheduler.shutdown()

app = FastAPI(title="KAIRIS API", lifespan=lifespan)
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_credentials=True, allow_methods=["*"], allow_headers=["*"])

# --- ESQUEMAS ---
class QuestCreate(BaseModel):
    title: str
    difficulty: str
    xp: int
    quest_type: str = "QUEST"

class QuestResponse(QuestCreate):
    id: int
    completed: bool
    is_archived: bool
    class Config: from_attributes = True

class UserResponse(BaseModel):
    username: str
    level: int
    current_xp: int
    max_xp: int
    archetype: str
    chests: int 
    current_hp: int 
    max_hp: int
    gold: int 
    class Config: from_attributes = True

class InventoryItemResponse(BaseModel):
    id: int
    name: str
    rarity: str
    class Config: from_attributes = True

class AllyCreate(BaseModel):
    name: str
    level: int = 1
    current_xp: int = 0
    archetype: str = "WARRIOR"

class LeaderboardEntry(BaseModel):
    rank: int
    name: str
    level: int
    current_xp: int
    archetype: str
    is_me: bool 

class ArchetypeUpdate(BaseModel):
    archetype: str

# --- ENDPOINTS DEL HÉROE Y MISIONES ---

@app.get("/user", response_model=UserResponse)
def get_user_stats(db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).first()
    if not user:
        user = models.UserDB(username="JUAN PABLO", level=1, current_xp=0, max_xp=1000, archetype="WARRIOR", chests=0, current_hp=150, max_hp=150, gold=200) # Guerrero base 150 HP
        db.add(user)
        db.commit()
        db.refresh(user)
    else:
        # --- PARCHE DE INGENIERÍA: MIGRACIÓN DE DATOS HEREDADOS ---
        # Si mi personaje es antiguo y se quedó con 100 de vida máxima siendo Guerrero, lo arreglo en silencio.
        if user.archetype == "WARRIOR" and user.max_hp < 150:
            user.max_hp = 150
            user.current_hp += 50
            if user.current_hp > user.max_hp: user.current_hp = user.max_hp
            db.commit()
            db.refresh(user)
            
    return user

@app.put("/user/archetype")
def update_archetype(data: ArchetypeUpdate, db: Session = Depends(database.get_db)):
    """Cambia mi clase y ajusta mis estadísticas vitales."""
    user = db.query(models.UserDB).first()
    if not user: raise HTTPException(status_code=404)
    
    if data.archetype == "WARRIOR":
        user.archetype = "WARRIOR"
        user.max_hp = 150
        user.current_hp += 50 # Bono al cambiar a tanque
        if user.current_hp > user.max_hp: user.current_hp = user.max_hp
    elif data.archetype == "MAGE":
        user.archetype = "MAGE"
        user.max_hp = 100
        if user.current_hp > 100: user.current_hp = 100 # Me vuelvo frágil

    db.commit()
    return {"message": f"Arquetipo forjado: {user.archetype}"}

@app.get("/quests", response_model=list[QuestResponse])
def get_quests(db: Session = Depends(database.get_db)):
    return db.query(models.QuestDB).filter(models.QuestDB.is_archived == False).all()

@app.post("/quests", response_model=QuestResponse)
def create_quest(quest: QuestCreate, db: Session = Depends(database.get_db)):
    db_quest = models.QuestDB(**quest.dict())
    db.add(db_quest)
    db.commit()
    db.refresh(db_quest)
    return db_quest

@app.put("/quests/{quest_id}/toggle")
def toggle_quest(quest_id: int, db: Session = Depends(database.get_db)):
    quest = db.query(models.QuestDB).filter(models.QuestDB.id == quest_id).first()
    user = db.query(models.UserDB).first()
    if not quest: raise HTTPException(status_code=404)
    
    # Recompensas base
    base_gold = 10
    if quest.difficulty == "MEDIUM": base_gold = 30
    elif quest.difficulty == "HARD": base_gold = 100

    # LÓGICA DE CLASE: El Mago gana +20% de XP y Oro
    actual_xp = quest.xp
    actual_gold = base_gold
    if user.archetype == "MAGE":
        actual_xp = int(quest.xp * 1.2)
        actual_gold = int(base_gold * 1.2)

    if quest.completed:
        quest.completed = False
        user.current_xp -= actual_xp
        user.gold -= actual_gold
        if user.current_xp < 0: user.current_xp = 0
        if user.gold < 0: user.gold = 0
    else:
        quest.completed = True
        user.current_xp += actual_xp
        user.gold += actual_gold
        
        heal = 5 
        if quest.difficulty == "EASY": heal = 2
        elif quest.difficulty == "HARD":
            heal = 10
            user.chests += 1 
            
        user.current_hp += heal
        if user.current_hp > user.max_hp: user.current_hp = user.max_hp
            
        if quest.quest_type == "QUEST":
            quest.is_archived = True
            
        if user.current_xp >= user.max_xp:
            user.level += 1
            user.current_xp -= user.max_xp 
            user.max_xp = int(user.max_xp * 1.2)
            user.chests += 3 
            user.current_hp = user.max_hp

    db.commit()
    return {"message": "Estado actualizado"}

@app.delete("/quests/{quest_id}")
def delete_quest(quest_id: int, db: Session = Depends(database.get_db)):
    quest = db.query(models.QuestDB).filter(models.QuestDB.id == quest_id).first()
    if not quest: raise HTTPException(status_code=404)
    db.delete(quest)
    db.commit()
    return {"message": "Actividad eliminada"}

# --- ENDPOINTS DE LOOT, DAÑO, CLAN Y TIENDA (SIN CAMBIOS) ---
@app.get("/inventory", response_model=list[InventoryItemResponse])
def get_inventory(db: Session = Depends(database.get_db)):
    return db.query(models.InventoryItemDB).all()

@app.post("/chests/open")
def open_chest(db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).first()
    if not user or user.chests <= 0: raise HTTPException(status_code=400)
    user.chests -= 1
    rewards_pool = [
        {"name": "Partida de Valorant / Zomboid", "rarity": "COMMON"},
        {"name": "Snack / Capricho Dulce", "rarity": "COMMON"},
        {"name": "Ver Episodio de Serie sin culpa", "rarity": "RARE"},
        {"name": "Comida Especial (Delivery)", "rarity": "EPIC"},
        {"name": "Día Libre de Código", "rarity": "EPIC"},
    ]
    chance = random.random()
    if chance < 0.10: reward = random.choice([r for r in rewards_pool if r["rarity"] == "EPIC"])
    elif chance < 0.40: reward = random.choice([r for r in rewards_pool if r["rarity"] == "RARE"])
    else: reward = random.choice([r for r in rewards_pool if r["rarity"] == "COMMON"])
    new_item = models.InventoryItemDB(name=reward["name"], rarity=reward["rarity"])
    db.add(new_item)
    db.commit()
    db.refresh(new_item)
    return {"message": "Cofre abierto", "item": new_item}

@app.post("/user/damage")
def take_damage(amount: int = 15, db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).first()
    if not user: raise HTTPException(status_code=404)
    # El guerrero mitiga el daño manual también
    if user.archetype == "WARRIOR" and amount >= 15: amount = 10
    
    user.current_hp -= amount
    if user.current_hp <= 0:
        user.current_xp = int(user.current_xp * 0.5)
        user.current_hp = user.max_hp
    db.commit()
    return {"current_hp": user.current_hp}

@app.post("/debug/force-midnight")
def force_midnight():
    midnight_auditor()
    return {"message": "Auditoría manual completada."}

@app.post("/clan/recruit")
def recruit_ally(ally: AllyCreate, db: Session = Depends(database.get_db)):
    new_ally = models.AllyDB(**ally.dict())
    db.add(new_ally)
    db.commit()
    db.refresh(new_ally)
    return {"message": f"Aliado reclutado."}

@app.get("/clan/leaderboard", response_model=list[LeaderboardEntry])
def get_leaderboard(db: Session = Depends(database.get_db)):
    me = db.query(models.UserDB).first()
    allies = db.query(models.AllyDB).all()
    competitors = [{"name": me.username, "level": me.level, "current_xp": me.current_xp, "archetype": me.archetype, "is_me": True}]
    for ally in allies:
        competitors.append({"name": ally.name, "level": ally.level, "current_xp": ally.current_xp, "archetype": ally.archetype, "is_me": False})
    competitors.sort(key=lambda x: (x["level"], x["current_xp"]), reverse=True)
    leaderboard = []
    for index, comp in enumerate(competitors):
        leaderboard.append(LeaderboardEntry(rank=index + 1, name=comp["name"], level=comp["level"], current_xp=comp["current_xp"], archetype=comp["archetype"], is_me=comp["is_me"]))
    return leaderboard

SHOP_CATALOG = [
    {"id": "pot_heal", "name": "Poción de Vitalidad", "description": "Restaura 30 HP al instante. Útil para evadir castigos.", "cost": 50, "type": "CONSUMABLE"},
    {"id": "loot_epic", "name": "Permiso: Día Libre", "description": "Añade un Día Libre a tu inventario real.", "cost": 800, "type": "LOOT"},
    {"id": "cosmetic_halo", "name": "Halo de Sabiduría", "description": "Objeto Cosmético Épico. (Preparando Avatar)", "cost": 2500, "type": "COSMETIC"}
]

@app.get("/shop")
def get_shop_items(): return SHOP_CATALOG

@app.post("/shop/buy/{item_id}")
def buy_item(item_id: str, db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).first()
    item = next((i for i in SHOP_CATALOG if i["id"] == item_id), None)
    if not item: raise HTTPException(status_code=404)
    if user.gold < item["cost"]: raise HTTPException(status_code=400, detail="Oro insuficiente")
    
    user.gold -= item["cost"]
    message = ""
    if item["type"] == "CONSUMABLE" and item_id == "pot_heal":
        user.current_hp += 30
        if user.current_hp > user.max_hp: user.current_hp = user.max_hp
        message = f"Recuperaste 30 HP."
    elif item["type"] == "LOOT":
        db.add(models.InventoryItemDB(name=item["name"], rarity="EPIC"))
        message = "¡Objeto Épico adquirido!"
    elif item["type"] == "COSMETIC":
        db.add(models.InventoryItemDB(name=item["name"], rarity="COSMETIC"))
        message = "¡Cosmético adquirido!"
    db.commit()
    db.refresh(user)
    return {"message": message}