from datetime import datetime
from typing import Optional, List
import os
import shutil
import hashlib
import requests

from fastapi import FastAPI, UploadFile, Form, File, HTTPException, Depends
from fastapi.staticfiles import StaticFiles
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import create_engine, Column, Integer, String, TIMESTAMP, ForeignKey, DECIMAL, Boolean
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker, relationship
from pydantic import BaseModel

DATABASE_URL = "mysql+pymysql://root:@localhost/paquexpress_db"
engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(bind=engine)
Base = declarative_base()
app = FastAPI(title="API Logistica Paquexpress")

os.makedirs("uploads", exist_ok=True)
app.mount("/uploads", StaticFiles(directory="uploads"), name="uploads")

app.add_middleware(
    CORSMiddleware, allow_origins=["*"], allow_credentials=True, allow_methods=["*"], allow_headers=["*"],
)

class User(Base):
    __tablename__ = "tb_users"
    user_id = Column(Integer, primary_key=True, index=True)
    username = Column(String(50), unique=True)
    password_hash = Column(String(255))
    full_name = Column(String(100))
    rol = Column(String(20), default="agente")
    lat_actual = Column(DECIMAL(10, 8), nullable=True)
    lon_actual = Column(DECIMAL(11, 8), nullable=True)

class Paquete(Base):
    __tablename__ = "tb_paquetes"
    paquete_id = Column(Integer, primary_key=True, index=True)
    tracking_number = Column(String(50))
    destinatario = Column(String(100))
    direccion_entrega = Column(String(255))
    dest_lat = Column(DECIMAL(10, 8)) 
    dest_lon = Column(DECIMAL(11, 8)) 
    user_id = Column(Integer, ForeignKey("tb_users.user_id"))
    estado = Column(String(20), default="pendiente")
    visto = Column(Boolean, default=False)
    ruta_foto = Column(String(255), nullable=True)
    latitud = Column(DECIMAL(10, 8), nullable=True)
    longitud = Column(DECIMAL(11, 8), nullable=True)
    fecha_entrega = Column(TIMESTAMP, nullable=True)
    usuario = relationship("User")

Base.metadata.create_all(bind=engine)

class LoginModel(BaseModel):
    username: str
    password: str

class UbicacionAgente(BaseModel):
    user_id: int
    lat: float
    lon: float

class PaqueteCrear(BaseModel):
    tracking_number: str
    destinatario: str
    direccion_entrega: str
    user_id: int
    dest_lat: float 
    dest_lon: float

class UserSchema(BaseModel):
    user_id: int
    full_name: str
    username: str
    lat_actual: Optional[float] = None
    lon_actual: Optional[float] = None
    class Config: from_attributes = True

class PaqueteSchema(BaseModel):
    paquete_id: int
    tracking_number: str
    destinatario: str
    direccion_entrega: str
    dest_lat: Optional[float] = None
    dest_lon: Optional[float] = None
    estado: str
    visto: bool
    user_id: int
    ruta_foto: Optional[str] = None
    latitud: Optional[float] = None
    longitud: Optional[float] = None
    fecha_entrega: Optional[datetime] = None
    usuario: Optional[UserSchema] = None
    class Config: from_attributes = True

def get_db():
    db = SessionLocal()
    try: yield db
    finally: db.close()

def hash_password(password: str) -> str:
    return hashlib.md5(password.encode()).hexdigest()

@app.post("/login/")
def login(data: LoginModel, db=Depends(get_db)):
    user = db.query(User).filter(User.username == data.username).first()
    if not user or user.password_hash != hash_password(data.password):
        raise HTTPException(status_code=400, detail="Credenciales incorrectas")
    return {"msg": "OK", "user_id": user.user_id, "full_name": user.full_name, "rol": user.rol}

@app.post("/agente/ubicacion/")
def actualizar_ubicacion(data: UbicacionAgente, db=Depends(get_db)):
    user = db.query(User).filter(User.user_id == data.user_id).first()
    if user:
        user.lat_actual = data.lat
        user.lon_actual = data.lon
        db.commit()
    return {"msg": "Ubicación actualizada"}

@app.get("/mis_paquetes/{user_id}", response_model=List[PaqueteSchema])
def mis_paquetes(user_id: int, db=Depends(get_db)):
    return db.query(Paquete).filter(Paquete.user_id == user_id).all()

@app.put("/paquete/{paquete_id}/visto")
def marcar_visto(paquete_id: int, db=Depends(get_db)):
    p = db.query(Paquete).filter(Paquete.paquete_id == paquete_id).first()
    if p:
        p.visto = True
        db.commit()
    return {"msg": "Visto"}

@app.post("/completar_entrega/")
async def completar_entrega(
    paquete_id: int = Form(...),
    latitud: float = Form(...),
    longitud: float = Form(...),
    file: UploadFile = File(...),
    db=Depends(get_db)
):
    p = db.query(Paquete).filter(Paquete.paquete_id == paquete_id).first()
    if not p: raise HTTPException(status_code=404, detail="No encontrado")
    
    nombre = f"{datetime.now().strftime('%Y%m%d%H%M%S')}_{file.filename}"
    ruta = f"uploads/{nombre}"
    with open(ruta, "wb") as buffer: shutil.copyfileobj(file.file, buffer)

    p.estado = "entregado"
    p.ruta_foto = ruta
    p.latitud = latitud
    p.longitud = longitud
    p.fecha_entrega = datetime.now()
    db.commit()
    return {"msg": "Registrado"}

@app.get("/admin/paquetes/", response_model=List[PaqueteSchema])
def todos_los_paquetes(db=Depends(get_db)):
    return db.query(Paquete).all()

@app.get("/admin/agentes/", response_model=List[UserSchema])
def listar_agentes(db=Depends(get_db)):
    return db.query(User).filter(User.rol == 'agente').all()

@app.post("/admin/asignar/")
def asignar_paquete(data: PaqueteCrear, db=Depends(get_db)):
    nuevo = Paquete(
        tracking_number=data.tracking_number,
        destinatario=data.destinatario,
        direccion_entrega=data.direccion_entrega,
        dest_lat=data.dest_lat,
        dest_lon=data.dest_lon,
        user_id=data.user_id
    )
    db.add(nuevo)
    db.commit()
    return {"msg": "Asignado"}