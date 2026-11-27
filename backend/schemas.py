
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
