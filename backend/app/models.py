from sqlalchemy import Column, Integer, String, Boolean, ForeignKey, DateTime
from sqlalchemy.orm import relationship
from .database import Base
from datetime import datetime

class ClanDB(Base):
    __tablename__ = "clans"
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, unique=True, index=True)
    description = Column(String, default="Un nuevo gremio buscando la gloria.")
    level = Column(Integer, default=1)
    gold_pool = Column(Integer, default=0) # El tesoro compartido
    boss_hp = Column(Integer, default=5000) # La vida del Jefe de Incursión
    boss_max_hp = Column(Integer, default=5000)
    
    # --- NUEVOS CAMPOS: BENDICIONES DE GREMIO ---
    buff_xp_active = Column(Boolean, default=False)
    buff_xp_expires = Column(DateTime, nullable=True)
    buff_gold_active = Column(Boolean, default=False)
    buff_gold_expires = Column(DateTime, nullable=True)
    
    # Relación: Un clan tiene muchos miembros
    members = relationship("UserDB", back_populates="clan")

class UserDB(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True, index=True)
    username = Column(String, index=True)
    level = Column(Integer, default=1)
    current_xp = Column(Integer, default=0)
    max_xp = Column(Integer, default=1000)
    archetype = Column(String, default="WARRIOR")
    chests = Column(Integer, default=0)
    current_hp = Column(Integer, default=150)
    max_hp = Column(Integer, default=150)
    gold = Column(Integer, default=200)
    strength = Column(Integer, default=1)
    intelligence = Column(Integer, default=1)
    agility = Column(Integer, default=1)
    willpower = Column(Integer, default=1)
    
    clan_id = Column(Integer, ForeignKey("clans.id"), nullable=True)
    clan_role = Column(String, nullable=True) # NUEVO: MONARCA, BARÓN, CABALLERO, VASALLO
    clan = relationship("ClanDB", back_populates="members")

class QuestDB(Base):
    __tablename__ = "quests"
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String, index=True)
    difficulty = Column(String)
    xp = Column(Integer)
    completed = Column(Boolean, default=False)
    quest_type = Column(String, default="QUEST")
    is_archived = Column(Boolean, default=False)
    streak = Column(Integer, default=0)
    last_completed = Column(DateTime, nullable=True)
    attribute_target = Column(String, default="INT")

class InventoryItemDB(Base):
    __tablename__ = "inventory"
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, index=True)
    rarity = Column(String)
    item_type = Column(String, default="LOOT") 
    equip_slot = Column(String, nullable=True) 
    is_equipped = Column(Boolean, default=False) 
    stat_bonus = Column(String, nullable=True) 
    required_class = Column(String, nullable=True)
    
# --- Añadir al final de models.py ---
class MessageDB(Base):
    __tablename__ = "messages"
    id = Column(Integer, primary_key=True, index=True)
    clan_id = Column(Integer, ForeignKey("clans.id"))
    username = Column(String)
    role = Column(String, nullable=True)
    content = Column(String)
    timestamp = Column(DateTime, default=datetime.now)