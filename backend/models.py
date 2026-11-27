
# Importation des types SQLAlchemy
from sqlalchemy import Column, Integer, String

# Importation de la classe de base
from database import Base


# Modèle représentant un contact dans la base
class Person(Base):

    # Nom de la table SQLite
    __tablename__ = "persons"

    # Identifiant unique du contact
    id = Column(
        Integer,
        primary_key=True,
        index=True
    )

    # Nom du contact
    nom = Column(
        String,
        index=True,
        nullable=False
    )

    # Prénom du contact
    prenom = Column(
        String,
        nullable=False
    )

    # Numéro unique du contact
    telephone = Column(
        String,
        unique=True,
        index=True,
        nullable=False
    )
