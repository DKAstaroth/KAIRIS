from fastapi import FastAPI, Depends, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
from pydantic import BaseModel
import random
from datetime import datetime, timedelta
from typing import Optional 
from contextlib import asynccontextmanager 
from apscheduler.schedulers.background import BackgroundScheduler 

from . import models, database

models.Base.metadata.create_all(bind=database.engine)

def midnight_auditor():
    db = database.SessionLocal()
    try:
        user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
        if not user: return 
        pending_habits = db.query(models.QuestDB).filter(models.QuestDB.completed == False, models.QuestDB.quest_type == "HABIT", models.QuestDB.is_archived == False).all()
        total_damage = 0
        for habit in pending_habits:
            habit.streak = 0
            if user.archetype == "WARRIOR":
                if habit.difficulty == "HARD": total_damage += 10
                elif habit.difficulty == "MEDIUM": total_damage += 5
                else: total_damage += 2 
            else: 
                if habit.difficulty == "HARD": total_damage += 15
                elif habit.difficulty == "MEDIUM": total_damage += 10
                else: total_damage += 5 
        if total_damage > 0:
            user.current_hp -= total_damage
            if user.current_hp <= 0:
                user.current_xp = int(user.current_xp * 0.5)
                user.current_hp = user.max_hp
        habits = db.query(models.QuestDB).filter(models.QuestDB.quest_type == "HABIT").all()
        for habit in habits: habit.completed = False 
        db.commit()
    except Exception as e: print(f"ERROR: {e}")
    finally: db.close()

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
    title: str; difficulty: str; xp: int; quest_type: str = "QUEST"; attribute_target: str = "INT" 

class QuestResponse(QuestCreate):
    id: int; completed: bool; is_archived: bool; streak: int = 0 
    class Config: from_attributes = True

class UserResponse(BaseModel):
    username: str; level: int; current_xp: int; max_xp: int; archetype: str
    chests: int; current_hp: int; max_hp: int; gold: int 
    strength: int; intelligence: int; agility: int; willpower: int
    clan_id: Optional[int] = None; clan_role: Optional[str] = None 
    class Config: from_attributes = True

class InventoryItemResponse(BaseModel):
    id: int; name: str; rarity: str; item_type: str
    equip_slot: Optional[str] = None; is_equipped: bool
    stat_bonus: Optional[str] = None; required_class: Optional[str] = None 
    class Config: from_attributes = True

class ArchetypeUpdate(BaseModel): archetype: str

class LeaderboardEntry(BaseModel): 
    id: int; rank: int; name: str; level: int; current_xp: int; archetype: str; role: Optional[str] = None; is_me: bool 

class ClanBase(BaseModel): name: str; description: str = "Un nuevo gremio surge."
class ClanResponse(ClanBase):
    id: int; level: int; gold_pool: int; boss_hp: int; boss_max_hp: int; member_count: int = 0
    buff_xp_active: bool = False     # <-- NUEVO: Le dice a Flutter si el XP está activo
    buff_gold_active: bool = False   # <-- NUEVO: Le dice a Flutter si el Oro está activo
    class Config: from_attributes = True

class ClanShopPurchase(BaseModel): item_id: str

# --- ENDPOINTS DEL HÉROE ---
@app.get("/user", response_model=UserResponse)
def get_user_stats(db: Session = Depends(database.get_db)):
    if not db.query(models.UserDB).filter(models.UserDB.username == "Sir Lancelot").first():
        db.add(models.UserDB(username="Sir Lancelot", level=6, current_xp=5800, max_xp=8000, archetype="WARRIOR", gold=500))
        db.add(models.UserDB(username="Morgana", level=5, current_xp=4200, max_xp=6000, archetype="MAGE", gold=500))
        db.commit()

    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    if not user:
        user = models.UserDB(username="JUAN PABLO", level=1, current_xp=0, max_xp=1000, archetype="WARRIOR", chests=0, current_hp=150, max_hp=150, gold=99999, strength=1, intelligence=1, agility=1, willpower=1)
        db.add(user); db.commit(); db.refresh(user)
    return user

@app.put("/user/archetype")
def update_archetype(data: ArchetypeUpdate, db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    if not user: raise HTTPException(status_code=404)
    if user.archetype == data.archetype: return {"message": "Ya eres de esta clase."}

    equipped_items = db.query(models.InventoryItemDB).filter(models.InventoryItemDB.is_equipped == True).all()
    
    def remove_stats(bonus_str: str):
        val = int(bonus_str.split()[0])
        attr = bonus_str.split()[1]
        if attr == "STR": user.strength -= val
        elif attr == "INT": user.intelligence -= val
        elif attr == "AGI": user.agility -= val
        elif attr == "WIL": user.willpower -= val
        elif attr == "HP": 
            user.max_hp -= val
            if user.current_hp > user.max_hp: user.current_hp = user.max_hp

    for item in equipped_items:
        if item.required_class and item.required_class != data.archetype:
            item.is_equipped = False 
            if item.stat_bonus:
                remove_stats(item.stat_bonus) 

    if data.archetype == "WARRIOR" and user.archetype == "MAGE":
        user.max_hp += 50
        user.current_hp += 50 
    elif data.archetype == "MAGE" and user.archetype == "WARRIOR":
        user.max_hp -= 50
        if user.current_hp > user.max_hp:
            user.current_hp = user.max_hp
            
    user.archetype = data.archetype
    db.commit()
    return {"message": f"Arquetipo forjado: {user.archetype}"}

@app.post("/user/damage")
def take_damage(amount: int = 15, db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    if user.archetype == "WARRIOR" and amount >= 15: amount = 10
    user.current_hp -= amount
    if user.current_hp <= 0:
        user.current_xp = int(user.current_xp * 0.5)
        user.current_hp = user.max_hp
    db.commit()
    return {"current_hp": user.current_hp}


# --- ENDPOINTS DE MISIONES ---
@app.get("/quests", response_model=list[QuestResponse])
def get_quests(db: Session = Depends(database.get_db)): 
    return db.query(models.QuestDB).filter(models.QuestDB.is_archived == False).all()

@app.post("/quests", response_model=QuestResponse)
def create_quest(quest: QuestCreate, db: Session = Depends(database.get_db)):
    db_quest = models.QuestDB(**quest.dict())
    db.add(db_quest); db.commit(); db.refresh(db_quest)
    return db_quest

@app.put("/quests/{quest_id}/toggle")
def toggle_quest(quest_id: int, db: Session = Depends(database.get_db)):
    quest = db.query(models.QuestDB).filter(models.QuestDB.id == quest_id).first()
    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    base_gold = 10 if quest.difficulty == "EASY" else (30 if quest.difficulty == "MEDIUM" else 100)

    if quest.completed:
        return {"message": "La misión ya fue sellada. No se puede revertir."}

    # 1. Lógica de Rachas (Hábitos)
    if quest.quest_type == "HABIT":
        now = datetime.now()
        if quest.last_completed:
            diff = now.date() - quest.last_completed.date()
            if diff.days == 1: quest.streak += 1
            elif diff.days > 1: quest.streak = 1
        else: quest.streak = 1
        quest.last_completed = now

    # Multiplicadores
    multiplier = 1.0
    if user.archetype == "MAGE": multiplier += 0.2
    if quest.streak >= 3: multiplier += 0.1
    if quest.streak >= 7: multiplier += 0.15
    
    # NUEVO: Lógica del Buff Global del Clan
    clan = None
    if user.clan_id:
        clan = db.query(models.ClanDB).filter(models.ClanDB.id == user.clan_id).first()
        if clan and clan.buff_xp_active and clan.buff_xp_expires:
            if clan.buff_xp_expires > datetime.now():
                multiplier += 0.15 # ¡Estandarte de Sabiduría activo!
            else:
                clan.buff_xp_active = False # El estandarte expiró
    
    actual_xp = int(quest.xp * multiplier)
    actual_gold = int(base_gold * multiplier)

    # Aumento de Stats
    attr = quest.attribute_target.upper()
    if attr == "STR": user.strength += 1
    elif attr == "INT": user.intelligence += 1
    elif attr == "AGI": user.agility += 1
    elif attr == "WIL": user.willpower += 1

    # Completar misión y dar recompensas
    quest.completed = True
    user.current_xp += actual_xp
    user.gold += actual_gold
    
    heal = 2 if quest.difficulty == "EASY" else (5 if quest.difficulty == "MEDIUM" else 10)
    if quest.difficulty == "HARD": user.chests += 1 
        
    user.current_hp = min(user.max_hp, user.current_hp + heal)
    if quest.quest_type == "QUEST": quest.is_archived = True

    # --- ATAQUE AL JEFE DE CLAN ---
    if clan:
        daño = 10 
        if user.archetype == "WARRIOR": daño += (user.strength * 5)
        else: daño += (user.intelligence * 5)
        
        if quest.difficulty == "MEDIUM": daño = int(daño * 1.5)
        elif quest.difficulty == "HARD": daño = int(daño * 2.0)

        clan.boss_hp -= daño
        if clan.boss_hp <= 0:
            user.gold += 500
            user.chests += 2
            clan.boss_max_hp = int(clan.boss_max_hp * 1.5)
            clan.boss_hp = clan.boss_max_hp
        
    # Subida de Nivel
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
    db.query(models.QuestDB).filter(models.QuestDB.id == quest_id).delete(); db.commit()
    return {"message": "Actividad eliminada"}


# --- GESTIÓN DE INVENTARIO Y TIENDA ---
@app.get("/inventory", response_model=list[InventoryItemResponse])
def get_inventory(db: Session = Depends(database.get_db)): return db.query(models.InventoryItemDB).all()

@app.put("/inventory/{item_id}/equip")
def toggle_equip(item_id: int, db: Session = Depends(database.get_db)):
    item = db.query(models.InventoryItemDB).filter(models.InventoryItemDB.id == item_id).first()
    if not item or item.item_type != "EQUIPMENT": raise HTTPException(status_code=400, detail="Item no equipable")
    
    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    
    if item.required_class and item.required_class != user.archetype:
        clase_traducida = "GUERRERO" if item.required_class == "WARRIOR" else "MAGO"
        raise HTTPException(status_code=400, detail=f"Incompatible. Requiere maestría de {clase_traducida}.")
    
    def apply_stats(bonus_str: str, is_equipping: bool):
        val = int(bonus_str.split()[0])
        attr = bonus_str.split()[1]
        modifier = val if is_equipping else -val
        
        if attr == "STR": user.strength += modifier
        elif attr == "INT": user.intelligence += modifier
        elif attr == "AGI": user.agility += modifier
        elif attr == "WIL": user.willpower += modifier
        elif attr == "HP": 
            user.max_hp += modifier
            if is_equipping: user.current_hp += val
            if user.current_hp > user.max_hp: user.current_hp = user.max_hp

    if item.is_equipped:
        item.is_equipped = False
        if item.stat_bonus: apply_stats(item.stat_bonus, False)
    else:
        equipped_in_slot = db.query(models.InventoryItemDB).filter(
            models.InventoryItemDB.is_equipped == True,
            models.InventoryItemDB.equip_slot == item.equip_slot
        ).first()
        
        if equipped_in_slot:
            equipped_in_slot.is_equipped = False
            if equipped_in_slot.stat_bonus: apply_stats(equipped_in_slot.stat_bonus, False)

        item.is_equipped = True
        if item.stat_bonus: apply_stats(item.stat_bonus, True)

    db.commit()
    return {"message": "Equipamiento modificado con éxito"}

SHOP_CATALOG = [
    {"id": "pot_heal", "name": "Poción de Vida", "description": "Restaura 50 HP al instante.", "cost": 50, "type": "CONSUMABLE", "effect": "HEAL", "value": 50},
    {"id": "pot_xp", "name": "Elixir de Conocimiento", "description": "Otorga 150 XP puros.", "cost": 120, "type": "CONSUMABLE", "effect": "XP", "value": 150},
    {"id": "w_wpn1", "name": "Espada Ancha", "description": "+2 Fuerza", "cost": 250, "type": "EQUIPMENT", "equip_slot": "WEAPON", "stat_bonus": "+2 STR", "required_class": "WARRIOR"},
    {"id": "w_head1", "name": "Yelmo de Hierro", "description": "+20 Vida Max", "cost": 300, "type": "EQUIPMENT", "equip_slot": "HEAD", "stat_bonus": "+20 HP", "required_class": "WARRIOR"},
    {"id": "w_body1", "name": "Cota de Mallas", "description": "+40 Vida Max", "cost": 500, "type": "EQUIPMENT", "equip_slot": "BODY", "stat_bonus": "+40 HP", "required_class": "WARRIOR"},
    {"id": "m_wpn1", "name": "Bastón de Roble", "description": "+2 Inteligencia", "cost": 250, "type": "EQUIPMENT", "equip_slot": "WEAPON", "stat_bonus": "+2 INT", "required_class": "MAGE"},
    {"id": "m_head1", "name": "Sombrero de Erudito", "description": "+2 Voluntad", "cost": 300, "type": "EQUIPMENT", "equip_slot": "HEAD", "stat_bonus": "+2 WIL", "required_class": "MAGE"},
    {"id": "m_body1", "name": "Túnica Rúnica", "description": "+15 Vida Max", "cost": 500, "type": "EQUIPMENT", "equip_slot": "BODY", "stat_bonus": "+15 HP", "required_class": "MAGE"},
    {"id": "u_acc1", "name": "Anillo de Aguante", "description": "+30 Vida Max", "cost": 400, "type": "EQUIPMENT", "equip_slot": "ACCESSORY", "stat_bonus": "+30 HP", "required_class": None},
]

@app.get("/shop")
def get_shop_items(): return SHOP_CATALOG

@app.post("/shop/buy/{item_id}")
def buy_item(item_id: str, db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    item = next((i for i in SHOP_CATALOG if i["id"] == item_id), None)
    if not item: raise HTTPException(status_code=404)
    if user.gold < item["cost"]: raise HTTPException(status_code=400, detail="Oro insuficiente")
    
    user.gold -= item["cost"]
    
    if item["type"] == "CONSUMABLE":
        if item.get("effect") == "HEAL":
            user.current_hp = min(user.max_hp, user.current_hp + item["value"])
        elif item.get("effect") == "XP":
            user.current_xp += item["value"]
            if user.current_xp >= user.max_xp:
                user.level += 1
                user.current_xp -= user.max_xp
                user.max_xp = int(user.max_xp * 1.2)
                user.chests += 3
                user.current_hp = user.max_hp
    elif item["type"] == "EQUIPMENT":
        db.add(models.InventoryItemDB(
            name=item["name"], rarity="RARE" if item["cost"] >= 400 else "COMMON",
            item_type="EQUIPMENT", equip_slot=item["equip_slot"], 
            stat_bonus=item["stat_bonus"], required_class=item.get("required_class")
        ))
    db.commit()
    return {"message": f"Transacción exitosa: {item['name']}"}

@app.post("/chests/open")
def open_chest(db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    if not user or user.chests <= 0: raise HTTPException(status_code=400, detail="No posees cofres cerrados")
    user.chests -= 1
    roll = random.random()
    if roll < 0.50: 
        options = ["Piedra de Afilar", "Libro Viejo", "Mineral de Cobre"]
        reward = {"name": random.choice(options), "rarity": "COMMON", "item_type": "LOOT", "equip_slot": None, "stat_bonus": None, "required_class": None}
    elif roll < 0.85: 
        options = [{"name": "Daga de Asesino", "equip_slot": "WEAPON", "stat_bonus": "+2 AGI", "req": None}]
        c = random.choice(options)
        reward = {"name": c["name"], "rarity": "RARE", "item_type": "EQUIPMENT", "equip_slot": c["equip_slot"], "stat_bonus": c["stat_bonus"], "required_class": c["req"]}
    else: 
        reward = {"name": "Corona del Arquitecto", "rarity": "EPIC", "item_type": "EQUIPMENT", "equip_slot": "HEAD", "stat_bonus": "+10 WIL", "required_class": None}

    new_item = models.InventoryItemDB(**reward)
    db.add(new_item); db.commit(); db.refresh(new_item)
    return {"message": "¡El cofre se abrió!", "item": new_item}

# ==========================================
# --- EL PODER DEL IMPERIO (CLANES) ---
# ==========================================

@app.get("/clans", response_model=list[ClanResponse])
def get_all_clans(db: Session = Depends(database.get_db)):
    clans = db.query(models.ClanDB).all()
    result = []
    for c in clans:
        c_dict = c.__dict__.copy()
        c_dict["member_count"] = db.query(models.UserDB).filter(models.UserDB.clan_id == c.id).count()
        result.append(c_dict)
    return result

@app.post("/clans/create")
def create_clan(data: ClanBase, db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    if user.clan_id is not None: raise HTTPException(status_code=400, detail="Ya tienes clan.")
    if user.gold < 500: raise HTTPException(status_code=400, detail="Falta oro.")

    user.gold -= 500
    new_clan = models.ClanDB(name=data.name, description=data.description)
    db.add(new_clan); db.commit(); db.refresh(new_clan)
    
    user.clan_id = new_clan.id
    user.clan_role = "MONARCA"
    
    lancelot = db.query(models.UserDB).filter(models.UserDB.username == "Sir Lancelot").first()
    morgana = db.query(models.UserDB).filter(models.UserDB.username == "Morgana").first()
    if lancelot and lancelot.clan_id is None: 
        lancelot.clan_id = new_clan.id; lancelot.clan_role = "CABALLERO"
    if morgana and morgana.clan_id is None: 
        morgana.clan_id = new_clan.id; morgana.clan_role = "VASALLO"
        
    db.commit()
    return {"message": f"Has fundado {new_clan.name}. ¡Larga vida al Rey!"}

@app.post("/clans/{clan_id}/join")
def join_clan(clan_id: int, db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    clan = db.query(models.ClanDB).filter(models.ClanDB.id == clan_id).first()
    user.clan_id = clan.id
    user.clan_role = "VASALLO"
    db.commit()
    return {"message": f"Te uniste a {clan.name}."}

@app.post("/clans/leave")
def leave_clan(db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    if user.clan_role == "MONARCA": raise HTTPException(status_code=400, detail="Debes abdicar o disolver.")
    user.clan_id = None; user.clan_role = None
    db.commit()
    return {"message": "Has abandonado tu clan."}

class DonateRequest(BaseModel):
    amount: int

@app.post("/clans/donate")
def donate_to_clan(data: DonateRequest, db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    if not user.clan_id: raise HTTPException(status_code=400, detail="No tienes clan.")
    if user.gold < data.amount or data.amount <= 0: raise HTTPException(status_code=400, detail="No tienes suficiente oro.")

    clan = db.query(models.ClanDB).filter(models.ClanDB.id == user.clan_id).first()
    user.gold -= data.amount
    clan.gold_pool += data.amount
        
    db.commit()
    return {"message": f"Has donado {data.amount} de oro al tesoro."}


# ==========================================
# --- EL MERCADO DEL MONARCA (NUEVO) ---
# ==========================================
@app.post("/clans/shop/buy")
def buy_clan_shop_item(data: ClanShopPurchase, db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    
    # Validaciones
    if not user or not user.clan_id:
        raise HTTPException(status_code=400, detail="No perteneces a ningún Imperio.")
    if user.clan_role != "MONARCA":
        raise HTTPException(status_code=403, detail="Solo el Monarca puede gastar los fondos.")
        
    clan = db.query(models.ClanDB).filter(models.ClanDB.id == user.clan_id).first()
    if not clan: raise HTTPException(status_code=404, detail="El Imperio no existe.")

    # 1. EXPANDIR IMPERIO
    if data.item_id == "UPGRADE_CLAN":
        cost = clan.level * 1000
        if clan.gold_pool < cost:
            raise HTTPException(status_code=400, detail=f"Fondos insuficientes. Requiere {cost} de Oro.")
            
        clan.gold_pool -= cost
        clan.level += 1
        clan.boss_max_hp = int(clan.boss_max_hp * 1.5) 
        clan.boss_hp = clan.boss_max_hp
        db.commit()
        return {"message": f"¡El Imperio ha ascendido al Nivel {clan.level}!"}

    # 2. COFRE DE HERMANDAD
    elif data.item_id == "BROTHERHOOD_CHESTS":
        members = db.query(models.UserDB).filter(models.UserDB.clan_id == clan.id).all()
        cost = len(members) * 500
        
        if clan.gold_pool < cost:
            raise HTTPException(status_code=400, detail=f"Fondos insuficientes. Requiere {cost} de Oro.")
            
        clan.gold_pool -= cost
        for member in members: member.chests += 1
            
        db.commit()
        return {"message": f"¡Cargamento enviado a {len(members)} vasallos!"}

    # 3. ESTANDARTE DE SABIDURÍA
    elif data.item_id == "BUFF_XP":
        cost = 2000
        if clan.gold_pool < cost:
            raise HTTPException(status_code=400, detail=f"Fondos insuficientes. Requiere {cost} de Oro.")
            
        if clan.buff_xp_active and clan.buff_xp_expires and clan.buff_xp_expires > datetime.now():
            raise HTTPException(status_code=400, detail="Este estandarte ya está alzado.")
            
        clan.gold_pool -= cost
        clan.buff_xp_active = True
        clan.buff_xp_expires = datetime.now() + timedelta(days=1)
        db.commit()
        return {"message": "¡Estandarte de Sabiduría alzado! +15% XP por 24 horas."}
        
    else:
        raise HTTPException(status_code=400, detail="Artículo desconocido.")


# ==========================================
# --- EL JUICIO DEL MONARCA ---
# ==========================================
class RoleUpdate(BaseModel):
    role: str

@app.put("/clans/members/{target_id}/role")
def change_member_role(target_id: int, data: RoleUpdate, db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    if user.clan_role != "MONARCA": raise HTTPException(status_code=403, detail="No tienes autoridad.")
    
    target = db.query(models.UserDB).filter(models.UserDB.id == target_id).first()
    if not target or target.clan_id != user.clan_id: raise HTTPException(status_code=404, detail="Sujeto no válido.")

    if data.role == "MONARCA":
        user.clan_role = "BARÓN" 
        target.clan_role = "MONARCA"
        msg = f"Has coronado a {target.username} como nuevo líder."
    else:
        target.clan_role = data.role
        msg = f"Has nombrado a {target.username} como {data.role}."
        
    db.commit()
    return {"message": msg}

@app.delete("/clans/members/{target_id}/kick")
def kick_member(target_id: int, db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    if user.clan_role != "MONARCA": raise HTTPException(status_code=403, detail="No tienes autoridad.")
    
    target = db.query(models.UserDB).filter(models.UserDB.id == target_id).first()
    if not target or target.clan_id != user.clan_id: raise HTTPException(status_code=404, detail="Sujeto no válido.")
    
    target.clan_id = None
    target.clan_role = None
    db.commit()
    return {"message": f"Has exiliado a {target.username} del Imperio."}

@app.post("/clans/abdicate")
def abdicate_clan(db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    if user.clan_role != "MONARCA": raise HTTPException(status_code=403, detail="Solo el Monarca puede ceder el trono.")
    user.clan_id = None; user.clan_role = None; db.commit()
    return {"message": "Has cedido el trono al vacío. Vuelves a caminar solo."}

@app.delete("/clans/dissolve")
def dissolve_clan(db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    if user.clan_role != "MONARCA": raise HTTPException(status_code=403, detail="No tienes poder.")
    
    target_clan_id = user.clan_id 
    members = db.query(models.UserDB).filter(models.UserDB.clan_id == target_clan_id).all()
    for m in members:
        m.clan_id = None; m.clan_role = None
        
    db.query(models.ClanDB).filter(models.ClanDB.id == target_clan_id).delete()
    db.commit()
    return {"message": "El Gremio ha sido disuelto y reducido a cenizas."}

@app.get("/clan/leaderboard", response_model=list[LeaderboardEntry])
def get_leaderboard(db: Session = Depends(database.get_db)):
    me = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    if not me.clan_id: return []

    members = db.query(models.UserDB).filter(models.UserDB.clan_id == me.clan_id).all()
    
    leaderboard = []
    for m in members:
        leaderboard.append({
            "id": m.id, 
            "name": m.username, 
            "level": m.level, 
            "current_xp": m.current_xp, 
            "archetype": m.archetype, 
            "role": m.clan_role, 
            "is_me": m.id == me.id
        })
        
    sorted_players = sorted(leaderboard, key=lambda x: x["current_xp"], reverse=True)
    final_leaderboard = []
    for index, player in enumerate(sorted_players):
        player["rank"] = index + 1
        final_leaderboard.append(player)
        
    return final_leaderboard

# ==========================================
# --- LA TABERNA (CHAT DE CLAN) ---
# ==========================================
class ChatMessageCreate(BaseModel):
    content: str

class ChatMessageResponse(BaseModel):
    id: int
    username: str
    role: Optional[str] = None
    content: str
    timestamp: datetime
    class Config: from_attributes = True

@app.get("/clans/chat", response_model=list[ChatMessageResponse])
def get_clan_chat(db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    if not user or not user.clan_id: return []
    messages = db.query(models.MessageDB).filter(models.MessageDB.clan_id == user.clan_id).order_by(models.MessageDB.timestamp.asc()).limit(50).all()
    return messages

@app.post("/clans/chat", response_model=ChatMessageResponse)
def send_clan_chat(message: ChatMessageCreate, db: Session = Depends(database.get_db)):
    user = db.query(models.UserDB).filter(models.UserDB.username == "JUAN PABLO").first()
    if not user or not user.clan_id: raise HTTPException(status_code=400, detail="No tienes clan para hablar.")
    
    new_msg = models.MessageDB(
        clan_id=user.clan_id, username=user.username, role=user.clan_role,
        content=message.content, timestamp=datetime.now()
    )
    db.add(new_msg); db.commit(); db.refresh(new_msg)
    
    if "hola" in message.content.lower():
        npc_msg = models.MessageDB(
            clan_id=user.clan_id, username="Sir Lancelot", role="CABALLERO",
            content=f"¡Saludos, {user.username}! Mi espada está a tu servicio.", timestamp=datetime.now()
        )
        db.add(npc_msg); db.commit()
        
    return new_msg