Sistema de Tokenización de Habilidades (Skill Tokenization System)

Este proyecto implementa un sistema de tokenización de habilidades utilizando medallas (badges) que se otorgan según las capacitaciones recibidas. El sistema está diseñado para gestionar la creación de perfiles de operarios, instructores y la emisión de credenciales de habilidades.

Contenido

Descripción del Proyecto
Estructuras Principales
Funciones Clave
Eventos
Instalación y Uso
Contribuciones
Descripción del Proyecto
Este sistema permite a los instructores registrar a los operarios, emitir medallas de habilidades y registrar evaluaciones. Las medallas son transferibles y se pueden revocar si es necesario. Además, se incluye un sistema de feedback para que los operarios puedan evaluar a sus instructores.

Estructuras Principales

AdminCap:
Estructura que representa al administrador general de las capacitaciones.

InstructorCap:
Estructura que permite a un instructor emitir insignias y registrar instrucción y evaluaciones.

OperatorProfile:
Perfil del operador que contiene información sobre el titular de las credenciales.

SkillBadge:
Credencial que representa una habilidad específica, que incluye información sobre el nivel y el estado de la medalla.

Funciones Clave

create_adminCap: Crea un nuevo administrador que puede registrar instructores.
register_instructor: Registra un nuevo instructor en el sistema.
register_operator: Registra un nuevo operario y su perfil.
mint_badge_by_instructor: Emite una nueva medalla de habilidad a un operario.
revoke_badge: Revoca una medalla emitida por un instructor.
record_evaluation: Registra la evaluación de un operario en una habilidad específica.
close_gap: Registra el cierre de una brecha en la capacitación.
rate_instructor: Permite a un operario evaluar a su instructor.


Eventos

El sistema incluye varios eventos para auditoría e indexación, como:

InstructorRegistered: Evento que se dispara cuando un instructor es registrado.

BadgeMinted: Evento que se dispara cuando se emite una nueva medalla.

EvaluationRecorded: Evento que se dispara cuando se registra una evaluación.
