/* Lista de tarefas em Progress OpenEdge ABL.
   No Proenv do OpenEdge, execute: pro -p todolist.p
   As tarefas existem somente durante a execucao. */

DEFINE TEMP-TABLE ttTarefa NO-UNDO
    FIELD id        AS INTEGER
    FIELD descricao AS CHARACTER FORMAT "x(50)"
    FIELD concluida AS LOGICAL INITIAL FALSE
    INDEX ixTarefa IS UNIQUE PRIMARY id.

DEFINE VARIABLE proximoId AS INTEGER   NO-UNDO INITIAL 1.
DEFINE VARIABLE opcao     AS CHARACTER NO-UNDO FORMAT "x(1)".

DEFINE FRAME quadroMenu
    opcao LABEL "Opcao"
    HEADER
        "1 - Adicionar tarefa" SKIP
        "2 - Listar tarefas" SKIP
        "3 - Marcar como concluida" SKIP
        "4 - Excluir tarefa" SKIP
        "5 - Editar tarefa" SKIP
        "0 - Sair" SKIP(1)
    WITH CENTERED SIDE-LABELS 1 DOWN TITLE "Lista de tarefas".

REPEAT ON ENDKEY UNDO, LEAVE:
    opcao = "".
    CLEAR FRAME quadroMenu NO-PAUSE.
    SET opcao GO-ON(RETURN) WITH FRAME quadroMenu.
    HIDE FRAME quadroMenu NO-PAUSE.

    CASE opcao:
        WHEN "1" THEN RUN adicionarTarefa.
        WHEN "2" THEN RUN listarTarefas.
        WHEN "3" THEN RUN alterarTarefa (INPUT 1).
        WHEN "4" THEN RUN alterarTarefa (INPUT 2).
        WHEN "5" THEN RUN alterarTarefa (INPUT 3).
        WHEN "0" THEN LEAVE.
        OTHERWISE
            MESSAGE "Escolha uma das opcoes do menu."
                VIEW-AS ALERT-BOX WARNING.
    END CASE.
END.

QUIT.

PROCEDURE adicionarTarefa:
    DEFINE VARIABLE descricao AS CHARACTER NO-UNDO FORMAT "x(50)".
    DEFINE FRAME quadroAdicionar
        descricao LABEL "Descricao"
        WITH CENTERED SIDE-LABELS TITLE "Adicionar tarefa".

    CLEAR FRAME quadroAdicionar NO-PAUSE.
    DO ON ENDKEY UNDO, RETURN:
        SET descricao GO-ON(RETURN) WITH FRAME quadroAdicionar.
    END.
    HIDE FRAME quadroAdicionar NO-PAUSE.

    descricao = TRIM(descricao).
    IF descricao = ? OR descricao = "" THEN DO:
        MESSAGE "Digite uma descricao para a tarefa."
            VIEW-AS ALERT-BOX WARNING.
        RETURN.
    END.

    CREATE ttTarefa.
    ASSIGN
        ttTarefa.id        = proximoId
        ttTarefa.descricao = descricao
        proximoId          = proximoId + 1.

    MESSAGE "Tarefa adicionada. ID:" ttTarefa.id
        VIEW-AS ALERT-BOX INFO.
END PROCEDURE.

PROCEDURE listarTarefas:
    DEFINE VARIABLE linhasExibidas AS INTEGER NO-UNDO.

    DEFINE FRAME quadroLista
        ttTarefa.id FORMAT ">>>>>>>>>9" COLUMN-LABEL "ID"
        ttTarefa.descricao COLUMN-LABEL "Descricao"
        ttTarefa.concluida FORMAT "Concluida/Pendente" COLUMN-LABEL "Situacao"
        WITH CENTERED 10 DOWN TITLE "Tarefas".

    FIND FIRST ttTarefa USE-INDEX ixTarefa NO-ERROR.
    IF NOT AVAILABLE ttTarefa THEN DO:
        MESSAGE "Nenhuma tarefa cadastrada." VIEW-AS ALERT-BOX INFO.
        RETURN.
    END.

    CLEAR FRAME quadroLista ALL NO-PAUSE.
    DO WHILE AVAILABLE ttTarefa:
        IF linhasExibidas = 10 THEN DO:
            PAUSE MESSAGE "Pressione uma tecla para ver mais tarefas.".
            CLEAR FRAME quadroLista ALL NO-PAUSE.
            linhasExibidas = 0.
        END.

        IF linhasExibidas > 0 THEN DOWN WITH FRAME quadroLista.
        DISPLAY ttTarefa.id ttTarefa.descricao ttTarefa.concluida
            WITH FRAME quadroLista.

        linhasExibidas = linhasExibidas + 1.
        FIND NEXT ttTarefa USE-INDEX ixTarefa NO-ERROR.
    END.

    PAUSE MESSAGE "Pressione uma tecla para voltar ao menu.".
    HIDE FRAME quadroLista NO-PAUSE.
END PROCEDURE.

PROCEDURE alterarTarefa:
    DEFINE INPUT PARAMETER acao AS INTEGER NO-UNDO.
    DEFINE VARIABLE idTarefa AS INTEGER NO-UNDO FORMAT ">>>>>>>>>9".
    DEFINE VARIABLE descricao AS CHARACTER NO-UNDO FORMAT "x(50)".
    DEFINE FRAME quadroAlterar
        idTarefa LABEL "ID da tarefa"
        WITH CENTERED SIDE-LABELS TITLE "Alterar tarefa".
    DEFINE FRAME quadroEditar
        descricao LABEL "Nova descricao"
        WITH CENTERED SIDE-LABELS TITLE "Editar tarefa".

    IF acao = ? OR acao < 1 OR acao > 3 THEN DO:
        MESSAGE "Acao invalida." VIEW-AS ALERT-BOX WARNING.
        RETURN.
    END.

    CLEAR FRAME quadroAlterar NO-PAUSE.
    DO ON ENDKEY UNDO, RETURN:
        SET idTarefa GO-ON(RETURN) WITH FRAME quadroAlterar.
    END.
    HIDE FRAME quadroAlterar NO-PAUSE.

    FIND ttTarefa WHERE ttTarefa.id = idTarefa NO-ERROR.
    IF NOT AVAILABLE ttTarefa THEN DO:
        MESSAGE "Tarefa nao encontrada." VIEW-AS ALERT-BOX WARNING.
        RETURN.
    END.

    IF acao = 1 THEN DO:
        ttTarefa.concluida = TRUE.
        MESSAGE "Tarefa concluida." VIEW-AS ALERT-BOX INFO.
    END.
    ELSE IF acao = 2 THEN DO:
        DELETE ttTarefa.
        MESSAGE "Tarefa excluida." VIEW-AS ALERT-BOX INFO.
    END.
    ELSE IF acao = 3 THEN DO:
        descricao = ttTarefa.descricao.
        CLEAR FRAME quadroEditar NO-PAUSE.
        DO ON ENDKEY UNDO, RETURN:
            UPDATE descricao GO-ON(RETURN) WITH FRAME quadroEditar.
        END.
        HIDE FRAME quadroEditar NO-PAUSE.

        descricao = TRIM(descricao).
        IF descricao = ? OR descricao = "" THEN DO:
            MESSAGE "Digite uma descricao para a tarefa."
                VIEW-AS ALERT-BOX WARNING.
            RETURN.
        END.

        ttTarefa.descricao = descricao.
        MESSAGE "Tarefa editada." VIEW-AS ALERT-BOX INFO.
    END.

END PROCEDURE.
