module tthm::skill_tthm {
    use std::string::{String};
    use sui::vec_map::{VecMap};
    use sui::event;

    /// Códigos de dominio (alineados al flujos)
    const AREA_0: u8 = 0; //Area 1
    const AREA_1: u8 = 1; //Area 2
    const AREA_2: u8 = 2; //Area 3
    const AREA_3: u8 = 3; //Area 4

    /// Códigos de Estado
    const STAGE_0: u8 = 0; //Primer estado
    const STAGE_1: u8 = 1;  //Segundo estado
    const STAGE_2: u8 = 2;  //Tercer estado
    const STAGE_3: u8 = 3;  //Cuarto estado

    ///Tipo de evaluacion
    const EVAL_TEO: u8  = 0; // teorica
    const EVAL_PRA: u8  = 1; // practica

    /// AdminCap es el administrador general de las capacitaciones
    public struct AdminCap has key, store { id: UID }

    /// Capacidad para actuar como Instructor (emite insignias, registra instruccion y evaluaciones)
    public struct InstructorCap has key, store{
        id: UID,
        owner: address,
        categoria: String, // opcional (p.ej. "Senior", "Especialista")
        grupo: u8          // 1..4 según pantallas
    }

    /// Perfil de Operador (titular de las credenciales(insignias))
    public struct OperatorProfile has key, store {
        id: UID,
        owner: address,
        // Privacidad: guarda hashes para (RUT/nombre).
        nombre_hash: String,
        rut_hash: u8,
        cargo_actual: String,
        area: u8,     
        grupo: u8     // 1..4
    }

    /// Credencial/NFT de habilidad (transferible insignia seteable)
    public struct SkillBadge has key, store {
        id: UID,
        skill: String, // habilidad
        level: u64, //etapa, nivel
        evidence_hash: VecMap<u8, String>,
        issuer: address,     // instructor emisor
        operator: address,   // dueño (operario)
        area: u8,            
        stage: u8,           // estado
        transferable: bool,
        issued_at_epoch: u64
    }

    /// Eventos (auditoría/indexación)
    public struct InstructorRegistered has drop, copy { instructor: address, categoria: String, grupo: u8 }
    public struct OperatorRegistered has drop, copy { operator: address, area: u8, grupo: u8 }
    public struct BadgeMinted has drop, copy { badge_id: ID, operator: address, instructor: address, skill: String, level: u64, area: u8, stage: u8 }
    public struct BadgeRevoked has drop, copy { badge_id: ID, by: address }
    public struct EvaluationRecorded has key, store {
        id:UID,
        operator: address, 
        instructor: address, 
        skill: String, 
        evaluation: u8,   // EVAL_*
        result: u8, // libre: 0..100 o códigos
        notes: String
    }
    public struct GapClosed has key, store  { id:UID, operator: address, instructor: address, skill: String, notes: String }
    public struct InstructorFeedback has key, store {id:UID, operator: address, instructor: address, rating: u8, notes: String }


/*
    //Declaracion de constantes para manejo de errores
    #[error]
    const ADDRESS_INSTRUCTOR: vector<u8> = b"Falta ingresar el Address del instructor";
    #[error]
    const ADDRESS_OPERARIO: vector<u8> = b"Falta ingresar el Address del operario";
    #[error]
    const BADGES_EVIDENCIA: vector<u8> = b"Falta ingresar evidencia de la capacitación";
*/

    /// Funciona que Asignamos el administrador quién crea los Instructores
    #[allow(lint(self_transfer))]
    public fun create_adminCap(ctx: &mut TxContext) {
        let adminCap = AdminCap {
            id: object::new(ctx)
            };

        transfer::transfer(adminCap, ctx.sender());
    }   


    /// Función que registra el instructores
    #[allow(lint(self_transfer))] 
    public fun register_instructor(
        admin: &AdminCap,
        to: address,
        categoria: String,
        grupo: u8,            
        ctx: &mut TxContext
    ) {
        // admin solo se usa como autoridad
        let instructorCap = InstructorCap { id: object::new(ctx), owner: to, categoria, grupo };

    //    assert!(to==instructorCap.id.to, ADDRESS_INSTRUCTOR);

        transfer::transfer(instructorCap, ctx.sender());
    }

    /// Función que registra a un operario
    #[allow(lint(self_transfer))]
    public fun register_operator(
        adminCap: &AdminCap,
        to: address,
        nombre_hash: String,
        rut_hash: u8,
        cargo_actual: String,
        area: u8,
        grupo: u8,
        ctx: &mut TxContext
    ) {
        let profile = OperatorProfile {id: object::new(ctx), owner: to, nombre_hash, rut_hash, cargo_actual, 
            area, grupo};

    //    assert!(owner==profile.id.to, ADDRESS_OPERARIO);
     
        transfer::transfer(profile, to);
    }

/// Función para el Mint por Instructor hacia un Operador 
    #[allow(lint(self_transfer))]
    public fun mint_badge_by_instructor(
        instructor: &InstructorCap,
        operator_addr: address,
        skill: String,
        level: u64,
        evidence_hash: VecMap<u8, String>,
        area: u8,
        stage: u8,
        transferable: bool,
        issued_at_epoch: u64,
        ctx: &mut TxContext
    ) {
        let badge = SkillBadge {
            id: object::new(ctx),
            skill,
            level,
            evidence_hash,
            issuer: instructor.owner,
            operator: operator_addr,
            area,
            stage,
            transferable,
            issued_at_epoch
        };
        

        transfer::transfer(badge, operator_addr);
    }

/// Revocar una credencial (quema). Solo Instructor
    #[allow(lint(self_transfer))]
    public fun revoke_badge(
        _instructor: &InstructorCap,
        badge: SkillBadge,
        ctx: &mut TxContext
    ) {
        let bid = object::id(&badge);
        let SkillBadge { id, skill: _, level: _, evidence_hash: _, issuer: _, operator: _, area: _, stage: _, transferable: _, issued_at_epoch: _ } = badge;
        object::delete(id);

    }

    /// Registrar evaluación (teórica/práctica) del operador en una skill
    #[allow(lint(self_transfer))]
    public fun record_evaluation(
        instructor: &InstructorCap,
        operator_addr: address,
        skill: String,
        evaluation: u8,    // EVAL_TEO / EVAL_PRA
        result: u8,  // rango libre 0..100 o códigos internos
        notes: String,
        ctx: &mut TxContext
    ) {
        let evaluationRecorded = EvaluationRecorded {
            id: object::new(ctx),
            operator: operator_addr,
            instructor: instructor.owner,
            skill,
            evaluation,
            result,
            notes
        };
        transfer::transfer(evaluationRecorded, operator_addr);
    }

    /// Registrar cierre de brecha
    #[allow(lint(self_transfer))]
    public  fun close_gap(
        instructor: &InstructorCap,
        operator_addr: address,
        skill: String,
        notes: String,
        ctx: &mut TxContext
    ) {
        let gapClosed = GapClosed { id: object::new(ctx), operator: operator_addr, instructor: instructor.owner, skill, notes };
        transfer::transfer(gapClosed, operator_addr);
    }

    /// Feedback de Operador hacia Instructor (evalúa a tu instructor)
    #[allow(lint(self_transfer))]
    public entry fun rate_instructor(
        operator_profile: &OperatorProfile,
        instructor_addr: address,
        rating: u8,  // 1..7 o 1..5 según UI
        notes: String,
        ctx: &mut TxContext
    ) {
        let instructorFeedback = InstructorFeedback { id: object::new(ctx), operator: operator_profile.owner, instructor: instructor_addr, rating, notes };
        transfer::transfer(instructorFeedback, instructor_addr);
    }

    /// Hook para impedir transferencia si es soulbound
    #[allow(lint(self_transfer))]
    public fun before_transfer(badge: &SkillBadge, ctx: &mut TxContext) {
        if (!badge.transferable) { abort 0x1 }
    }

}
