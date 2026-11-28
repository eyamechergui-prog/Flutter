# Importation des composants SQLAlchemy
from sqlalchemy import create_engine, event
from sqlalchemy.orm import sessionmaker, declarative_base

# Importation pour localiser la base SQLite
from pathlib import Path


# ==================================================
# CONFIGURATION DE LA BASE DE DONNÉES
# ==================================================

BASE_DIR = Path(__file__).resolve().parent

DB_PATH = BASE_DIR / "contacts.db"

URL = f"sqlite:///{DB_PATH.as_posix()}"


# ==================================================
# CRÉATION DU MOTEUR SQLALCHEMY
# ==================================================

engine = create_engine(
    URL,
    connect_args={"check_same_thread": False}
)


# Activer la vérification des clés étrangères SQLite
@event.listens_for(engine, "connect")
def activer_cles_etrangeres(dbapi_connection, connection_record):

    cursor = dbapi_connection.cursor()

    cursor.execute("PRAGMA foreign_keys=ON")

    cursor.close()


# ==================================================
# CONFIGURATION DES SESSIONS
# ==================================================

SessionLocal = sessionmaker(
    autocommit=False,
    autoflush=False,
    bind=engine
)


# Classe de base des modèles
Base = declarative_base()


# ==================================================
# RÉCUPÉRATION D'UNE SESSION
# ==================================================

def get_db():

    db = SessionLocal()

    try:

        yield db

    finally:

        db.close()