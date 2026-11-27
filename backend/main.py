
# Importation des composants FastAPI
from fastapi import FastAPI, Depends, HTTPException

# Importation du middleware CORS
from fastapi.middleware.cors import CORSMiddleware

# Importation des composants SQLAlchemy
from sqlalchemy.orm import Session
from sqlalchemy.exc import IntegrityError

# Importation des fichiers du projet
from database import Base, engine, get_db
from models import Person
from schemas import PersonCreate, PersonResponse


# Création des tables si elles n'existent pas
Base.metadata.create_all(bind=engine)


# Création de l'application FastAPI
app = FastAPI(
    title="Contact API",
    description="API REST de gestion des contacts",
    version="1.0.0"
)


# Configuration CORS pour autoriser Flutter Web
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:8085",
        "http://127.0.0.1:8085"
    ],
    allow_methods=["*"],
    allow_headers=["*"]
)


# Route permettant de vérifier le fonctionnement du serveur
@app.get("/")
def accueil():

    return {
        "message": "API de gestion des contacts opérationnelle"
    }


# ==================================================
# READ : récupérer tous les contacts
# ==================================================

@app.get("/personnes", response_model=list[PersonResponse])
def get_persons(db: Session = Depends(get_db)):

    # Récupérer les contacts triés par nom
    return db.query(Person).order_by(Person.nom).all()


# ==================================================
# READ : récupérer un contact par son identifiant
# ==================================================

@app.get(
    "/personnes/{person_id}",
    response_model=PersonResponse
)
def get_person(
    person_id: int,
    db: Session = Depends(get_db)
):

    # Rechercher le contact par sa clé primaire
    person = db.get(Person, person_id)

    # Vérifier si le contact existe
    if person is None:
        raise HTTPException(
            status_code=404,
            detail="Personne non trouvée"
        )

    return person


# ==================================================
# CREATE : ajouter un nouveau contact
# ==================================================

@app.post("/personnes", response_model=PersonResponse)
def create_person(
    person: PersonCreate,
    db: Session = Depends(get_db)
):

    # Vérifier si le téléphone existe déjà
    existe = db.query(Person).filter(
        Person.telephone == person.telephone
    ).first()

    if existe:
        raise HTTPException(
            status_code=400,
            detail="Ce numéro existe déjà"
        )

    # Transformer les données Pydantic en objet SQLAlchemy
    db_person = Person(**person.model_dump())

    try:

        # Ajouter le contact
        db.add(db_person)

        # Enregistrer les modifications dans SQLite
        db.commit()

        # Récupérer notamment l'identifiant généré
        db.refresh(db_person)

        return db_person

    except IntegrityError:

        # Annuler la transaction en cas d'erreur
        db.rollback()

        raise HTTPException(
            status_code=400,
            detail="Impossible d'ajouter le contact"
        )


# ==================================================
# UPDATE : modifier un contact
# ==================================================

@app.put(
    "/personnes/{person_id}",
    response_model=PersonResponse
)
def update_person(
    person_id: int,
    person: PersonCreate,
    db: Session = Depends(get_db)
):

    # Rechercher le contact à modifier
    db_person = db.get(Person, person_id)

    if db_person is None:
        raise HTTPException(
            status_code=404,
            detail="Personne non trouvée"
        )

    # Vérifier que le téléphone n'appartient pas
    # à un autre contact
    existe = db.query(Person).filter(
        Person.telephone == person.telephone,
        Person.id != person_id
    ).first()

    if existe:
        raise HTTPException(
            status_code=400,
            detail="Ce numéro existe déjà"
        )

    # Modifier les informations du contact
    db_person.nom = person.nom
    db_person.prenom = person.prenom
    db_person.telephone = person.telephone

    try:

        # Enregistrer les modifications
        db.commit()
        db.refresh(db_person)

        return db_person

    except IntegrityError:

        db.rollback()

        raise HTTPException(
            status_code=400,
            detail="Impossible de modifier le contact"
        )


# ==================================================
# DELETE : supprimer un contact
# ==================================================

@app.delete("/personnes/{person_id}")
def delete_person(
    person_id: int,
    db: Session = Depends(get_db)
):

    # Rechercher le contact
    person = db.get(Person, person_id)

    if person is None:
        raise HTTPException(
            status_code=404,
            detail="Personne non trouvée"
        )

    # Supprimer le contact
    db.delete(person)

    # Enregistrer la suppression
    db.commit()

    return {
        "message": "Personne supprimée avec succès"
    }
