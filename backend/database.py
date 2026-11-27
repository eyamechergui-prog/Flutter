
# Importation des composants SQLAlchemy
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, declarative_base

# Adresse de la base de données SQLite
URL = "sqlite:///./contacts.db"

# Création du moteur de connexion à SQLite
engine = create_engine(
    URL,
    connect_args={"check_same_thread": False}
)

# Configuration des sessions de base de données
SessionLocal = sessionmaker(
    autocommit=False,
    autoflush=False,
    bind=engine
)

# Classe de base utilisée par les modèles
Base = declarative_base()


# Fonction permettant d'obtenir une session
def get_db():

    # Ouvrir une session
    db = SessionLocal()

    try:
        # Fournir la session à la route FastAPI
        yield db

    finally:
        # Fermer la session après utilisation
        db.close()
