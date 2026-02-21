from sqlalchemy import Column, Integer, String, Boolean
from .database import Base

class QuestDB(Base):
    __tablename__ = "quests"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String, index=True)
    difficulty = Column(String) 
    xp = Column(Integer)
    completed = Column(Boolean, default=False)
    quest_type = Column(String, default="QUEST") # "HABIT" o "QUEST"
    is_archived = Column(Boolean, default=False) 

class UserDB(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    username = Column(String, default="JUAN PABLO")
    level = Column(Integer, default=1)
    current_xp = Column(Integer, default=0)
    max_xp = Column(Integer, default=1000) 
    archetype = Column(String, default="WARRIOR")
    chests = Column(Integer, default=0) 
    current_hp = Column(Integer, default=100)
    max_hp = Column(Integer, default=100)
    
    # NUEVO: Mi billetera de monedas Kairis (Oro)
    gold = Column(Integer, default=0)

class InventoryItemDB(Base):
    __tablename__ = "inventory"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String) 
    rarity = Column(String) 
    user_id = Column(Integer, default=1) 

# =====================================================================
# NUEVA TABLA: SISTEMA SOCIAL (CLAN)
# =====================================================================
class AllyDB(Base):
    __tablename__ = "allies"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, index=True) # Nombre de mi aliado o rival
    level = Column(Integer, default=1) # Su nivel actual
    current_xp = Column(Integer, default=0) # Su XP para desempatar
    archetype = Column(String, default="WARRIOR") # "WARRIOR" o "MAGE"