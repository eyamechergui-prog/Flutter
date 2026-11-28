from sqlalchemy import (
    Column,
    Integer,
    String,
    ForeignKey,
    UniqueConstraint
)

from sqlalchemy.orm import relationship
from database import Base


# ==================================================
# MODÈLE USER : TABLE DES UTILISATEURS
# ==================================================

class User(Base):

    __tablename__ = "users"

    # Identifiant unique
    id = Column(Integer, primary_key=True, index=True)

    # Informations personnelles
    nom = Column(String, nullable=False)
    prenom = Column(String, nullable=False)

    # Adresse email unique
    email = Column(
        String,
        unique=True,
        index=True,
        nullable=False
    )

    # Mot de passe haché avec bcrypt
    password_hash = Column(String, nullable=False)

    # Relation : un utilisateur possède plusieurs contacts
    contacts = relationship(
        "Person",
        back_populates="owner"
    )


# ==================================================
# MODÈLE PERSON : TABLE DES CONTACTS
# ==================================================

class Person(Base):

    __tablename__ = "persons"

    # Un numéro doit être unique pour chaque utilisateur
    __table_args__ = (
        UniqueConstraint(
            "owner_id",
            "telephone",
            name="uq_owner_telephone"
        ),
    )

    # Identifiant unique du contact
    id = Column(Integer, primary_key=True, index=True)

    # Informations du contact
    nom = Column(String, index=True, nullable=False)

    prenom = Column(String, nullable=False)

    telephone = Column(
        String,
        index=True,
        nullable=False
    )

    # Clé étrangère vers le propriétaire du contact
    # Nullable pour conserver les anciens contacts
    # dont le propriétaire n'est pas encore connu
    owner_id = Column(
        Integer,
        ForeignKey("users.id"),
        nullable=True,
        index=True
    )

    # Relation vers l'utilisateur propriétaire
    owner = relationship(
        "User",
        back_populates="contacts"
    )