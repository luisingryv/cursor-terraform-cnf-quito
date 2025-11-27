# Proyecto Terraform - Demo WordPress + RDS MySQL en AWS

Este proyecto contiene la infraestructura como código (IaC) para desplegar una aplicación WordPress en una instancia EC2 con una base de datos MySQL en RDS, utilizando la VPC por defecto de AWS.

## 🎯 Objetivo

Este proyecto está diseñado para demostraciones en vivo y aprendizaje de Terraform con AWS. La infraestructura está organizada por servicios en carpetas numeradas para permitir un despliegue y destrucción controlados y ordenados.

## 📁 Estructura del Proyecto

```
repo-root/
│── README.md
│── docs/
│    └── arquitectura.md
│
├── 01_IAM/
│    ├── main.tf
│    ├── variables.tf
│    └── outputs.tf
│
├── 02_SECURITY_GROUPS/
│    ├── main.tf
│    ├── variables.tf
│    └── outputs.tf
│
├── 03_EC2/
│    ├── main.tf
│    ├── variables.tf
│    └── outputs.tf
│
└── 04_RDS/
     ├── main.tf
     ├── variables.tf
     └── outputs.tf
```

### Descripción de Módulos

- **01_IAM**: Define roles y perfiles de IAM necesarios para EC2 (acceso a CloudWatch y lectura de RDS).
- **02_SECURITY_GROUPS**: Crea los grupos de seguridad para EC2 (HTTP, HTTPS, SSH) y RDS (MySQL desde EC2).
- **03_EC2**: Despliega la instancia EC2 con una AMI de WordPress preconfigurada.
- **04_RDS**: Crea la instancia RDS MySQL que servirá como base de datos para WordPress.

## 🚀 Orden de Despliegue

Los módulos deben aplicarse en el orden numérico, ya que cada uno depende de los outputs de los anteriores:

```bash
# Si usas un profile de AWS CLI, configúralo primero:
export AWS_PROFILE=demo-terraform  # o el nombre de tu profile

# 1. Configurar IAM
cd 01_IAM
terraform init
terraform apply

# 2. Crear Security Groups
cd ../02_SECURITY_GROUPS
terraform init
terraform apply

# 3. Desplegar instancia EC2
cd ../03_EC2
terraform init
terraform apply

# 4. Crear base de datos RDS
cd ../04_RDS
terraform init
terraform apply -var="db_username=admin" -var="db_password=TuPasswordSeguro123!"
```

## 🗑️ Orden de Destrucción

Para destruir la infraestructura, sigue el orden inverso:

```bash
# 4. Destruir RDS primero
cd 04_RDS
terraform destroy

# 3. Destruir EC2
cd ../03_EC2
terraform destroy

# 2. Destruir Security Groups
cd ../02_SECURITY_GROUPS
terraform destroy

# 1. Destruir IAM (último)
cd ../01_IAM
terraform destroy
```

## ⚙️ Configuración Inicial

### Prerrequisitos

- Terraform instalado (versión >= 1.0)
- AWS CLI configurado con credenciales válidas
- Permisos de AWS adecuados para crear los recursos necesarios

### Configuración de AWS CLI con Profiles

Es recomendable usar **profiles de AWS CLI** para gestionar múltiples cuentas o entornos. Esto es especialmente útil en demos donde puedes tener diferentes cuentas de AWS.

#### 1. Crear un Profile de AWS CLI

Configura un profile específico para este proyecto:

```bash
# Crear un nuevo profile llamado "demo-terraform" (o el nombre que prefieras)
aws configure --profile demo-terraform
```

Se te pedirá:
- **AWS Access Key ID**: Tu clave de acceso
- **AWS Secret Access Key**: Tu clave secreta
- **Default region name**: `us-east-1` (o la región que prefieras)
- **Default output format**: `json` (recomendado)

#### 2. Verificar la Configuración

Verifica que el profile se haya creado correctamente:

```bash
# Ver todos los profiles configurados
aws configure list-profiles

# Verificar las credenciales del profile
aws sts get-caller-identity --profile demo-terraform
```

#### 3. Usar el Profile con Terraform

Terraform puede usar el profile de AWS CLI de dos formas:

**Opción A: Variable de entorno (Recomendado)**

Antes de ejecutar `terraform init` y `terraform apply`, exporta la variable de entorno:

```bash
# Linux/macOS
export AWS_PROFILE=demo-terraform

# Windows (PowerShell)
$env:AWS_PROFILE="demo-terraform"

# Windows (CMD)
set AWS_PROFILE=demo-terraform
```

Luego ejecuta Terraform normalmente:

```bash
cd 01_IAM
terraform init
terraform apply
```

**Opción B: Especificar en cada comando**

Puedes especificar el profile directamente en cada comando de Terraform:

```bash
cd 01_IAM
AWS_PROFILE=demo-terraform terraform init
AWS_PROFILE=demo-terraform terraform apply
```

**Opción C: Configurar en el provider (No recomendado para múltiples módulos)**

Si prefieres, puedes modificar cada `main.tf` para especificar el profile directamente en el provider:

```hcl
provider "aws" {
  region  = var.aws_region
  profile = "demo-terraform"  # Agregar esta línea
}
```

⚠️ **Nota**: La Opción A (variable de entorno) es la más flexible porque funciona para todos los módulos sin modificar código.

#### 4. Ejemplo Completo con Profile

```bash
# 1. Configurar el profile (solo una vez)
aws configure --profile demo-terraform

# 2. Exportar la variable de entorno
export AWS_PROFILE=demo-terraform

# 3. Aplicar los módulos en orden
cd 01_IAM
terraform init
terraform apply

cd ../02_SECURITY_GROUPS
terraform init
terraform apply

cd ../03_EC2
terraform init
terraform apply

cd ../04_RDS
terraform init
terraform apply -var="db_username=admin" -var="db_password=TuPasswordSeguro123!"
```

### Variables Requeridas

Cada módulo tiene sus propias variables. Revisa los archivos `variables.tf` de cada carpeta. Las variables más importantes son:

- **Región AWS**: Por defecto `us-east-1` (puede cambiarse en cada módulo)
- **IP para SSH**: En `02_SECURITY_GROUPS`, ajusta `my_ip_cidr` para restringir el acceso SSH
- **Credenciales RDS**: En `04_RDS`, define `db_username` y `db_password`

### Ejemplo de Uso

1. Configura tus credenciales de AWS (con profile o sin él):
   ```bash
   # Opción 1: Profile específico (recomendado)
   aws configure --profile demo-terraform
   export AWS_PROFILE=demo-terraform
   
   # Opción 2: Configuración por defecto
   aws configure
   ```

2. Ajusta las variables según necesites (especialmente `my_ip_cidr` en `02_SECURITY_GROUPS`)

3. Sigue el orden de despliegue indicado arriba

## 📝 Notas Importantes

- Este proyecto usa la **VPC por defecto** de AWS para simplificar la demo
- Los recursos están configurados con tamaños mínimos (t2.micro, db.t3.micro) para mantener costos bajos
- **⚠️ Seguridad**: En producción, NO dejes SSH abierto a `0.0.0.0/0`. Ajusta `my_ip_cidr` en `02_SECURITY_GROUPS`
- Todos los recursos tienen tags `Project = "demo-cursor-terraform"` y `Environment = "dev"`

## 📚 Documentación Adicional

Consulta `docs/arquitectura.md` para más detalles sobre la arquitectura y decisiones de diseño.

## 🎓 Propósito Educativo

Este proyecto está diseñado para:
- Aprender Terraform con AWS
- Demostraciones en vivo
- Experimentación controlada con infraestructura en la nube

---

**Nota**: Este es un proyecto de demostración. Para entornos de producción, considera implementar mejores prácticas de seguridad, alta disponibilidad y gestión de secretos.

