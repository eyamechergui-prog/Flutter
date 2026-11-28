
# Importation des composants Pydantic
from pydantic import BaseModel, ConfigDict, Field, field_validator

# Importation du module des expressions régulières
import re


# Schéma des données reçues lors de la création
# ou de la modification d'un contact
class PersonCreate(BaseModel):

    nom: str = Field(min_length=1)
    prenom: str = Field(min_length=1)
    telephone: str = Field(min_length=8, max_length=16)

    # Vérifier que les champs ne contiennent pas
    # uniquement des espaces
    @field_validator("nom", "prenom")
    @classmethod
    def verifier_nom(cls, value: str):

        value = value.strip()

        if not value:
            raise ValueError("Champ obligatoire")

        return value

    # Vérifier le format du numéro de téléphone
    @field_validator("telephone")
    @classmethod
    def verifier_telephone(cls, value: str):

        value = value.strip()

        if not re.fullmatch(r"\+?[0-9 ]{8,15}", value):
            raise ValueError("Numéro invalide")

        if not any(c.isdigit() for c in value):
            raise ValueError("Numéro invalide")

        return value


# Schéma des données retournées par l'API
class PersonResponse(BaseModel):

    id: int
    nom: str
    prenom: str
    telephone: str

    # Permet de convertir un objet SQLAlchemy
    # en réponse JSON
    model_config = ConfigDict(from_attributes=True)
    # ==================================================
# Schéma de création d'un utilisateur
# ==================================================

class UserCreate(BaseModel):

    nom: str = Field(min_length=1)
    prenom: str = Field(min_length=1)
    email: str = Field(min_length=3)
    password: str = Field(min_length=6)

    # Vérifier et normaliser l'adresse email
    @field_validator("email")
    @classmethod
    def valider_email(cls, value: str) -> str:

        value = value.strip().lower()

        if not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", value):
            raise ValueError("Adresse email invalide")

        return value

    # Vérifier la longueur maximale acceptée par bcrypt
    @field_validator("password")
    @classmethod
    def valider_password(cls, value: str) -> str:

        if len(value.encode("utf-8")) > 72:
            raise ValueError("Mot de passe trop long")

        return value

    # Vérifier le nom et le prénom
    @field_validator("nom", "prenom")
    @classmethod
    def valider_nom(cls, value: str) -> str:

        value = value.strip()

        if not value:
            raise ValueError("Champ obligatoire")

        return value


# ==================================================
# Schéma de réponse utilisateur
# ==================================================

class UserResponse(BaseModel):

    id: int
    nom: str
    prenom: str
    email: str

    # Autoriser la conversion des objets SQLAlchemy
    model_config = ConfigDict(from_attributes=True)
# ==================================================
# Schéma de connexion utilisateur
# ==================================================

class UserLogin(BaseModel):

    email: str
    password: str

    # Normaliser l'adresse email
    @field_validator("email")
    @classmethod
    def normaliser_email(cls, value: str) -> str:
        return value.strip().lower()


# ==================================================
# Schéma de réponse contenant le jeton JWT
# ==================================================

class TokenResponse(BaseModel):

    access_token: str
    token_type: str = "bearer"
