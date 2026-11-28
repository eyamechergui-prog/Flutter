# ==================================================
# IMPORTATIONS
# ==================================================

from fastapi import FastAPI, Depends, HTTPException
from fastapi.middleware.cors import CORSMiddleware

from fastapi.security import (
    HTTPBearer,
    HTTPAuthorizationCredentials
)

from sqlalchemy.orm import Session
from sqlalchemy.exc import IntegrityError

import jwt

from database import Base, engine, get_db

from models import Person, User

from schemas import (
    PersonCreate,
    PersonResponse,
    UserCreate,
    UserResponse,
    UserLogin,
    TokenResponse
)

from security import (
    hacher,
    verifier,
    creer_jeton,
    verifier_jeton
)


# ==================================================
# CRÉATION DES TABLES
# ==================================================

Base.metadata.create_all(bind=engine)


# ==================================================
# CONFIGURATION DE FASTAPI
# ==================================================

app = FastAPI(
    title="Contact API",
    description="API REST sécurisée de gestion des contacts",
    version="1.0.0"
)


# ==================================================
# CONFIGURATION CORS
# ==================================================

# Autoriser les requêtes provenant de Flutter Web
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:8085",
        "http://127.0.0.1:8085"
    ],
    allow_methods=["*"],
    allow_headers=["*"]
)


# ==================================================
# AUTHENTIFICATION BEARER
# ==================================================

bearer = HTTPBearer(auto_error=False)


# ==================================================
# RÉCUPÉRATION DE L'UTILISATEUR AUTHENTIFIÉ
# ==================================================

def utilisateur(
    credentials: HTTPAuthorizationCredentials = Depends(bearer),
    db: Session = Depends(get_db)
):

    # Vérifier la présence du JWT
    if credentials is None:

        raise HTTPException(
            status_code=401,
            detail="Authentification obligatoire",
            headers={"WWW-Authenticate": "Bearer"}
        )

    try:

        # Vérifier le JWT et récupérer l'identifiant
        user_id = int(
            verifier_jeton(credentials.credentials)
        )

    except jwt.ExpiredSignatureError:

        raise HTTPException(
            status_code=401,
            detail="Session expirée",
            headers={"WWW-Authenticate": "Bearer"}
        )

    except (jwt.InvalidTokenError, ValueError, TypeError):

        raise HTTPException(
            status_code=401,
            detail="Jeton invalide",
            headers={"WWW-Authenticate": "Bearer"}
        )

    # Rechercher l'utilisateur dans SQLite
    db_user = db.get(User, user_id)

    if db_user is None:

        raise HTTPException(
            status_code=401,
            detail="Utilisateur non trouvé",
            headers={"WWW-Authenticate": "Bearer"}
        )

    return db_user


# ==================================================
# FONCTION DE RECHERCHE D'UN CONTACT PERSONNEL
# ==================================================

def trouver_contact(
    person_id: int,
    user: User,
    db: Session
):

    # Rechercher un contact appartenant uniquement
    # à l'utilisateur authentifié
    person = db.query(Person).filter(
        Person.id == person_id,
        Person.owner_id == user.id
    ).first()

    # Retourner 404 si le contact n'existe pas
    # ou appartient à un autre utilisateur
    if person is None:

        raise HTTPException(
            status_code=404,
            detail="Personne non trouvée"
        )

    return person


# ==================================================
# ROUTE D'ACCUEIL
# ==================================================

@app.get("/")
def accueil():

    return {
        "message": "API de gestion des contacts opérationnelle"
    }


# ==================================================
# REGISTER : CRÉATION D'UN COMPTE
# ==================================================

@app.post(
    "/register",
    response_model=UserResponse,
    status_code=201
)
def register(
    user: UserCreate,
    db: Session = Depends(get_db)
):

    # Vérifier si l'adresse email existe déjà
    existe = db.query(User).filter(
        User.email == user.email
    ).first()

    if existe:

        raise HTTPException(
            status_code=409,
            detail="Cette adresse email existe déjà"
        )

    # Créer un utilisateur avec un mot de passe haché
    db_user = User(
        nom=user.nom,
        prenom=user.prenom,
        email=user.email,
        password_hash=hacher(user.password)
    )

    try:

        db.add(db_user)

        db.commit()

        db.refresh(db_user)

        return db_user

    except IntegrityError:

        db.rollback()

        raise HTTPException(
            status_code=409,
            detail="Impossible de créer le compte"
        )


# ==================================================
# LOGIN : AUTHENTIFICATION JWT
# ==================================================

@app.post(
    "/login",
    response_model=TokenResponse
)
def login(
    user: UserLogin,
    db: Session = Depends(get_db)
):

    # Rechercher l'utilisateur par son email
    db_user = db.query(User).filter(
        User.email == user.email
    ).first()

    # Vérifier l'existence du compte
    if db_user is None:

        raise HTTPException(
            status_code=401,
            detail="Email ou mot de passe incorrect"
        )

    # Vérifier le mot de passe
    if not verifier(
        user.password,
        db_user.password_hash
    ):

        raise HTTPException(
            status_code=401,
            detail="Email ou mot de passe incorrect"
        )

    # Générer un JWT contenant l'identifiant utilisateur
    token = creer_jeton(str(db_user.id))

    return {
        "access_token": token,
        "token_type": "bearer"
    }


# ==================================================
# READ : RÉCUPÉRER MES CONTACTS
# ==================================================

@app.get(
    "/personnes",
    response_model=list[PersonResponse]
)
def get_persons(
    db: Session = Depends(get_db),
    user: User = Depends(utilisateur)
):

    # Retourner uniquement les contacts
    # de l'utilisateur connecté
    return db.query(Person).filter(
        Person.owner_id == user.id
    ).order_by(Person.nom).all()


# ==================================================
# READ : RÉCUPÉRER UN CONTACT PAR ID
# ==================================================

@app.get(
    "/personnes/{person_id}",
    response_model=PersonResponse
)
def get_person(
    person_id: int,
    db: Session = Depends(get_db),
    user: User = Depends(utilisateur)
):

    # Vérifier que le contact appartient à l'utilisateur
    return trouver_contact(
        person_id,
        user,
        db
    )


# ==================================================
# CREATE : AJOUTER UN CONTACT
# ==================================================

@app.post(
    "/personnes",
    response_model=PersonResponse
)
def create_person(
    person: PersonCreate,
    db: Session = Depends(get_db),
    user: User = Depends(utilisateur)
):

    # Vérifier si le numéro existe déjà
    # dans les contacts de cet utilisateur
    existe = db.query(Person).filter(
        Person.telephone == person.telephone,
        Person.owner_id == user.id
    ).first()

    if existe:

        raise HTTPException(
            status_code=400,
            detail="Ce numéro existe déjà"
        )

    # Créer le contact
    # Le propriétaire est déterminé par le JWT
    db_person = Person(
        nom=person.nom,
        prenom=person.prenom,
        telephone=person.telephone,
        owner_id=user.id
    )

    try:

        db.add(db_person)

        db.commit()

        db.refresh(db_person)

        return db_person

    except IntegrityError:

        db.rollback()

        raise HTTPException(
            status_code=400,
            detail="Impossible d'ajouter le contact"
        )


# ==================================================
# UPDATE : MODIFIER UN CONTACT
# ==================================================

@app.put(
    "/personnes/{person_id}",
    response_model=PersonResponse
)
def update_person(
    person_id: int,
    person: PersonCreate,
    db: Session = Depends(get_db),
    user: User = Depends(utilisateur)
):

    # Vérifier que le contact appartient à l'utilisateur
    db_person = trouver_contact(
        person_id,
        user,
        db
    )

    # Vérifier les doublons dans ses propres contacts
    existe = db.query(Person).filter(
        Person.telephone == person.telephone,
        Person.owner_id == user.id,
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

    # Le propriétaire ne peut pas être modifié

    try:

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
# DELETE : SUPPRIMER UN CONTACT
# ==================================================

@app.delete("/personnes/{person_id}")
def delete_person(
    person_id: int,
    db: Session = Depends(get_db),
    user: User = Depends(utilisateur)
):

    # Vérifier que le contact appartient à l'utilisateur
    db_person = trouver_contact(
        person_id,
        user,
        db
    )

    try:

        # Supprimer uniquement son propre contact
        db.delete(db_person)

        db.commit()

        return {
            "message": "Personne supprimée avec succès"
        }

    except IntegrityError:

        db.rollback()

        raise HTTPException(
            status_code=400,
            detail="Impossible de supprimer le contact"
        )