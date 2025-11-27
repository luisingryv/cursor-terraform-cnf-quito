# Arquitectura del Proyecto

## Diagrama de Arquitectura

```
                    Internet
                       |
                       | HTTP/HTTPS (80, 443)
                       | SSH (22) desde IP permitida
                       v
            ┌─────────────────────┐
            │   Security Group    │
            │      (EC2)          │
            │  - HTTP: 0.0.0.0/0  │
            │  - HTTPS: 0.0.0.0/0 │
            │  - SSH: IP específica│
            └─────────────────────┘
                       |
                       v
            ┌─────────────────────┐
            │   EC2 Instance      │
            │   (WordPress AMI)   │
            │   t2.micro          │
            │   + IAM Role        │
            └─────────────────────┘
                       |
                       | MySQL (3306)
                       | desde SG_EC2
                       v
            ┌─────────────────────┐
            │   Security Group    │
            │      (RDS)          │
            │  - MySQL: SG_EC2    │
            └─────────────────────┘
                       |
                       v
            ┌─────────────────────┐
            │   RDS MySQL         │
            │   db.t3.micro       │
            │   (VPC Default)     │
            └─────────────────────┘
```

## Componentes de la Infraestructura

### 01_IAM

**Propósito**: Define los permisos necesarios para que la instancia EC2 pueda:
- Escribir logs en CloudWatch
- Leer información de RDS (opcional, útil para monitoreo)

**Recursos**:
- IAM Role para EC2
- IAM Instance Profile asociado al role
- Políticas IAM necesarias

**Outputs**:
- ARN del role
- Nombre del instance profile (usado por EC2)

### 02_SECURITY_GROUPS

**Propósito**: Controla el tráfico de red hacia y desde los recursos.

**Recursos**:
- **Security Group para EC2** (`sg_ec2`):
  - HTTP (80) desde cualquier lugar (0.0.0.0/0)
  - HTTPS (443) desde cualquier lugar (0.0.0.0/0)
  - SSH (22) solo desde IP configurable (`my_ip_cidr`)

- **Security Group para RDS** (`sg_rds`):
  - MySQL (3306) solo desde el Security Group de EC2

**Nota de Seguridad**: El acceso SSH está limitado por defecto, pero en producción deberías restringir aún más el acceso HTTP/HTTPS si es posible.

### 03_EC2

**Propósito**: Despliega la instancia EC2 que ejecutará WordPress.

**Recursos**:
- Instancia EC2 con:
  - AMI de WordPress (buscada automáticamente)
  - Tipo t2.micro (free tier elegible)
  - IP pública habilitada
  - Security Group de EC2
  - IAM Instance Profile

**Características**:
- Usa la VPC por defecto de AWS
- Se despliega en una subnet pública de la VPC por defecto
- User data opcional para configuraciones adicionales

### 04_RDS

**Propósito**: Proporciona la base de datos MySQL para WordPress.

**Recursos**:
- Instancia RDS MySQL con:
  - Engine: MySQL (versión estable)
  - Tipo: db.t3.micro (free tier elegible)
  - Storage: 20GB (mínimo recomendado)
  - Security Group de RDS
  - En la VPC por defecto

**Características**:
- No es accesible públicamente (solo desde EC2)
- Credenciales gestionadas por variables de Terraform
- Backup automático deshabilitado por defecto (para demo)

## Flujo de Datos

1. **Usuario → EC2**: Los usuarios acceden a WordPress vía HTTP/HTTPS desde Internet
2. **EC2 → RDS**: WordPress se conecta a MySQL en RDS usando el puerto 3306
3. **EC2 → CloudWatch**: La instancia EC2 puede enviar logs a CloudWatch (gracias al IAM role)

## VPC por Defecto

Este proyecto utiliza la **VPC por defecto** de AWS para simplificar la configuración. La VPC por defecto:
- Ya existe en tu cuenta de AWS
- Tiene subnets públicas y privadas preconfiguradas
- Tiene un Internet Gateway asociado
- Es ideal para demos y pruebas rápidas

**Nota**: En producción, se recomienda crear una VPC dedicada con subnets en múltiples AZs para alta disponibilidad.

## Consideraciones de Seguridad

### ⚠️ Para Demostraciones
- SSH abierto a una IP específica (configurable)
- HTTP/HTTPS abierto a Internet (necesario para acceso web)
- RDS solo accesible desde EC2

### 🔒 Para Producción
- Implementar WAF (Web Application Firewall)
- Usar bastion host para SSH en lugar de acceso directo
- Habilitar SSL/TLS para conexiones RDS
- Usar AWS Secrets Manager para credenciales
- Implementar Network ACLs adicionales
- Considerar usar VPC dedicada con arquitectura más restrictiva

## Costos Estimados (Free Tier)

Con configuración de free tier:
- **EC2 t2.micro**: Gratis (750 horas/mes durante 12 meses)
- **RDS db.t3.micro**: Gratis (750 horas/mes durante 12 meses)
- **Storage RDS**: ~$0.10/GB/mes (20GB = ~$2/mes)
- **Data Transfer**: Primeros 100GB/mes gratis

**Total estimado para demo**: ~$2-5/mes (fuera de free tier) o $0 dentro de free tier.

## Orden de Dependencias

```
01_IAM
  └──> (outputs: instance_profile_name)
       │
02_SECURITY_GROUPS
  └──> (outputs: sg_ec2_id, sg_rds_id, vpc_id)
       │
03_EC2 ──┐
        │ (usa: instance_profile_name, sg_ec2_id)
        │
04_RDS ──┘
        (usa: sg_rds_id, vpc_id)
```

## Configuración de AWS CLI con Profiles

### ¿Por qué usar Profiles?

Los profiles de AWS CLI permiten:
- Gestionar múltiples cuentas de AWS en la misma máquina
- Separar entornos (dev, staging, production)
- Facilitar el cambio entre cuentas sin reconfigurar
- Mejor organización en demos y presentaciones

### Configuración Paso a Paso

#### 1. Crear el Profile

```bash
aws configure --profile demo-terraform
```

Ingresa:
- **AWS Access Key ID**: Tu Access Key
- **AWS Secret Access Key**: Tu Secret Key
- **Default region**: `us-east-1`
- **Default output format**: `json`

#### 2. Verificar el Profile

```bash
# Listar todos los profiles
aws configure list-profiles

# Verificar identidad del profile
aws sts get-caller-identity --profile demo-terraform
```

#### 3. Usar con Terraform

**Método recomendado: Variable de entorno**

```bash
# Exportar el profile antes de ejecutar Terraform
export AWS_PROFILE=demo-terraform

# Ahora todos los comandos de Terraform usarán este profile
cd 01_IAM
terraform init
terraform apply
```

**Ventajas de este método**:
- Funciona para todos los módulos automáticamente
- No requiere modificar código
- Fácil de cambiar entre profiles
- Compatible con scripts y automatización

**Alternativa: Por comando**

```bash
# Especificar el profile en cada comando
AWS_PROFILE=demo-terraform terraform init
AWS_PROFILE=demo-terraform terraform apply
```

### Ubicación de los Archivos de Configuración

Los profiles se guardan en:
- **Linux/macOS**: `~/.aws/credentials` y `~/.aws/config`
- **Windows**: `%USERPROFILE%\.aws\credentials` y `%USERPROFILE%\.aws\config`

Ejemplo de `~/.aws/credentials`:
```ini
[demo-terraform]
aws_access_key_id = AKIAIOSFODNN7EXAMPLE
aws_secret_access_key = wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY
```

Ejemplo de `~/.aws/config`:
```ini
[profile demo-terraform]
region = us-east-1
output = json
```

### Troubleshooting

**Error: "Unable to locate credentials"**
- Verifica que el profile existe: `aws configure list-profiles`
- Asegúrate de haber exportado `AWS_PROFILE`
- Verifica las credenciales: `aws sts get-caller-identity --profile demo-terraform`

**Error: "The security token included in the request is invalid"**
- Las credenciales pueden haber expirado
- Regenera las Access Keys en la consola de AWS IAM
- Reconfigura el profile: `aws configure --profile demo-terraform`

**Terraform no usa el profile**
- Verifica que `AWS_PROFILE` esté exportado: `echo $AWS_PROFILE`
- En Windows PowerShell, usa: `$env:AWS_PROFILE="demo-terraform"`
- Reinicia la terminal después de exportar la variable

## Propósito del Proyecto

Este proyecto está diseñado específicamente para:
- **Demostraciones en vivo**: Estructura clara y fácil de seguir
- **Aprendizaje de Terraform**: Código comentado y organizado
- **Experimentación controlada**: Módulos independientes permiten aplicar/destruir por partes
- **Integración con Cursor**: Ejemplo práctico de uso de IA para generar infraestructura

---

**Última actualización**: Proyecto generado para demo con Cursor + Terraform

