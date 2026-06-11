#!/bin/bash
# =============================================================================
# 01_inputs.sh
# PURPOSE: Generate inputs with total independence. Each method reads its own
#          basis sets, active spaces, and roots without affecting the others.
#          Includes a scalable function for multiple custom basis sets.
# =============================================================================
set -e

# =============================================================================
# ── GENERAL VARIABLES ────────────────────────────────────────────────────────
# =============================================================================
XYZFILE="methane.xyz"
BASENAME="methane"

# =============================================================================
# ── RESOURCES PER METHOD ─────────────────────────────────────────────────────
# =============================================================================
HF_CHARGE=0; HF_MULT=1; HF_NPROCS=6; HF_MAXCORE=2730
MP2_CHARGE=0; MP2_MULT=1; MP2_NPROCS=6; MP2_MAXCORE=2730
EOM_CHARGE=0; EOM_MULT=1; EOM_NPROCS=4; EOM_MAXCORE=2730
CAS_CHARGE=0; CAS_MULT_SYS=1; CAS_NPROCS=6; CAS_MAXCORE=2730
CASLR_CHARGE=0; CASLR_MULT_SYS=1; CASLR_NPROCS=6; CASLR_MAXCORE=2730
ALLIRR_CHARGE=0; ALLIRR_MULT_SYS=1; ALLIRR_NPROCS=6; ALLIRR_MAXCORE=2730

# =============================================================================
# ── CUSTOM BASIS SETS BLOCKS ─────────────────────────────────────────────────
# Add custom basis sets as text blocks here. Use them by putting "CUSTOM_TAG" 
# in the arrays below.
# =============================================================================
CUSTOM_SADLEJ_BLOCK="%basis
  NewGTO H
    S 4
      1 33.685014 0.006068
      2 5.094788 0.045316
      3 1.158786 0.202846
      4 0.325840 0.503709
    S 1
      1 0.102741 1.00000
    S 1
      1 0.032400 1.00000
    P 2
      1 1.1588 0.188440
      2 0.3258 0.882420
    P 2
      1 0.1027 0.117800
      2 0.0324 0.004200
  end
  NewGTO C
    S 5
      1 5240.6353 0.000937
      2 782.20480 0.007228
      3 178.35083 0.036344
      4 50.815942 0.130600
      5 16.823562 0.318931
    S 2
      1 6.175776 0.438742
      2 2.418049 0.214974
    S 1
      1 0.511900 1.0
    S 1
      1 0.156590 1.0
    S 1
      1 0.047900 1.0
    P 4
      1 18.841800 0.013887
      2 4.159240 0.086279
      3 1.206710 0.288744
      4 0.385540 0.499411
    P 1
      1 0.121940 1.0
    P 1
      1 0.038568 1.0
    D 2
      1 1.206710 0.262852
      2 0.385540 0.804300
    D 2
      1 0.121940 0.653500
      2 0.038658 0.863600
  end
end"

CUSTOM_SADLEJ_PLUS_BLOCK="%basis
  NewGTO H
    S 4
      1 33.685014 0.006068
      2 5.094788 0.045316
      3 1.158786 0.202846
      4 0.325840 0.503709
    S 1
      1 0.102741 1.00000
    S 1
      1 0.032400 1.00000
    S 1
      1 0.0102000 1.0000000
    S 1
      1 0.0032200 1.0000000
    P 2
      1 1.1588 0.188440
      2 0.3258 0.882420
    P 2
      1 0.1027 0.117800
      2 0.0324 0.004200
    P 1
      1 0.0102000 1.0000000
  end
  NewGTO C
    S 5
      1 5240.6353 0.000937
      2 782.20480 0.007228
      3 178.35083 0.036344
      4 50.815942 0.130600
      5 16.823562 0.318931
    S 2
      1 6.175776 0.438742
      2 2.418049 0.214974
    S 1
      1 0.511900 1.0
    S 1
      1 0.156590 1.0
    S 1
      1 0.047900 1.0
    S 1
      1 0.0147000 1.0000000
    S 1
      1 0.0044800 1.0000000
    P 4
      1 18.841800 0.013887
      2 4.159240 0.086279
      3 1.206710 0.288744
      4 0.385540 0.499411
    P 1
      1 0.121940 1.0
    P 1
      1 0.038568 1.0
    P 1
      1 0.0120000 1.0000000
    D 2
      1 1.206710 0.262852
      2 0.385540 0.804300
    D 2
      1 0.121940 0.653500
      2 0.038658 0.863600
    D 1
      1 0.0120000 1.0000000
  end
end"

# =============================================================================
# ── CUSTOM BASIS LOGIC ROUTINE ───────────────────────────────────────────────
# =============================================================================
assign_basis_logic() {
    local BASIS_TAG="$1"
    
    case "$BASIS_TAG" in
        CUSTOM_SADLEJ)
            INP_BASIS_LINE=""
            INP_BASIS_BLOCK="$CUSTOM_SADLEJ_BLOCK"
            ;;
        CUSTOM_SADLEJ_PLUS)
            INP_BASIS_LINE=""
            INP_BASIS_BLOCK="$CUSTOM_SADLEJ_PLUS_BLOCK"
            ;;
        *)
            INP_BASIS_LINE="$BASIS_TAG"
            INP_BASIS_BLOCK=""
            ;;
    esac
}

# =============================================================================
# ── INDEPENDENT BASIS SETS PER METHOD ────────────────────────────────────────
# Format: "FOLDER_ID:BASIS_NAME"
# =============================================================================
HF_BASIS=(
    "def2tzvppd:def2-TZVPP"
    "pcseg3:pcseg-3"
    "sadlej:CUSTOM_SADLEJ"
    "sadlejplus:CUSTOM_SADLEJ_PLUS"
    "def2qzvppd:def2-QZVPPD"
)

MP2_BASIS=(
    "def2tzvppd:def2-TZVPP"
    "pcseg3:pcseg-3"
    "sadlej:CUSTOM_SADLEJ"
    "sadlejplus:CUSTOM_SADLEJ_PLUS"
    "def2qzvppd:def2-QZVPPD"
)

EOM_BASIS=(
    "def2tzvppd:def2-TZVPPD"
    "augccpvqz:aug-cc-pVQZ"
)

CAS_BASIS=(
    "def2tzvppd:def2-TZVPPD"
    "pcseg3:aug-pcseg-3"
)

CASLR_BASIS=(
    "def2tzvppd:def2-TZVPPD"
    #"pcseg3:aug-pcseg-3"
    #"sadlej:CUSTOM_SADLEJ"
    #"sadlejplus:CUSTOM_SADLEJ_PLUS"
    #"def2qzvppd:def2-QZVPPD"
)

ALLIRR_BASIS=(
    "def2tzvppd:def2-TZVPPD"
    "pcseg3:aug-pcseg-3"
)

# =============================================================================
# ── ACTIVE SPACES AND ROOTS ──────────────────────────────────────────────────
# =============================================================================
CAS_ACTIVE_SPACES=("6,6" "8,8" "8,10")
CASLR_ACTIVE_SPACES=("4,4" "4,6" "6,6" "6,8" "8,8" "8,10")
ALLIRR_ACTIVE_SPACES=("6,6" "8,8" "8,10")

CAS_MULT=1 #%casscf excited states multiplicity
EOM_NROOTS_LIST=(50 100)
CAS_NROOTS_LIST=(25 50 100)
LR_NROOTS_LIST=(50 75 99)
CASLR_REF_NROOTS=1

# Symmetry configurations (including 100 and 200 roots for 0123)
SYM_ALLIRR=(
    "0,1,2,3:1,1,1,1:50,50,50,50"  # Sums 200 roots
    "0,1,2,3:1,1,1,1:25,25,25,25"  # Sums 100 roots
    "0,1:1,1:50,50"                # Sums 100 roots
    "0,2:1,1:50,50"                # Sums 100 roots
    "0,3:1,1:50,50"                # Sums 100 roots
)

# =============================================================================
# ── HELPER: FILE WRITING ─────────────────────────────────────────────────────
# =============================================================================
write_inp() {
    local FOLDER="$1"
    local INPFILE="$2"
    local CONTENT="$3"

    if [ -d "$FOLDER" ]; then
        echo "  -> Existing folder, skipping: $FOLDER"
        return 0
    fi
    mkdir -p "$FOLDER"
    echo "$CONTENT" > "$INPFILE"
    echo "  -> Generated: $INPFILE"
}

echo ""
echo "============================================="
echo " STARTING INPUT GENERATION"
echo "============================================="

# =============================================================================
# 1. HARTREE-FOCK
# =============================================================================
echo ""
echo "--- 1. HARTREE-FOCK ---"
for ENTRY in "${HF_BASIS[@]}"; do
    B_ID=$(echo "$ENTRY" | cut -d: -f1)
    B_HF=$(echo "$ENTRY" | cut -d: -f2)
    
    assign_basis_logic "$B_HF"

    HF_DIR="${BASENAME}_hf_${B_ID}"
    HF_INP="${HF_DIR}/${BASENAME}_hf_${B_ID}.inp"

    write_inp "$HF_DIR" "$HF_INP" "! RHF ${INP_BASIS_LINE} TightSCF Usesym
${INP_BASIS_BLOCK}

%maxcore ${HF_MAXCORE}

%pal
 nprocs ${HF_NPROCS}
end

%output
 print[p_mos] 1
 print[p_basis] 2
end

%method
 SymThresh 5.0e-2
end

* xyzfile ${HF_CHARGE} ${HF_MULT} ${XYZFILE}"
done

# =============================================================================
# 2. MP2
# =============================================================================
echo ""
echo "--- 2. MP2 ---"
for ENTRY in "${MP2_BASIS[@]}"; do
    B_ID=$(echo "$ENTRY" | cut -d: -f1)
    B_MP2=$(echo "$ENTRY" | cut -d: -f2)
    
    assign_basis_logic "$B_MP2"
    
    HF_DIR="${BASENAME}_hf_${B_ID}"
    MP2_DIR="${BASENAME}_mp2_${B_ID}"
    MP2_INP="${MP2_DIR}/${BASENAME}_mp2_${B_ID}.inp"

    write_inp "$MP2_DIR" "$MP2_INP" "! MP2 ${INP_BASIS_LINE} AutoAux TightSCF SP moread Usesym
${INP_BASIS_BLOCK}

%moinp \"${HF_DIR}/${BASENAME}_hf_${B_ID}.gbw\"

%scf
 ConvForced true
end

%maxcore ${MP2_MAXCORE}

%pal
 nprocs ${MP2_NPROCS}
end

%mp2
 Density relaxed
 NatOrbs true
end

%method
 SymThresh 5.0e-2
end

%output
   print[p_mos] 1
   print[p_basis] 2
end

* xyzfile ${MP2_CHARGE} ${MP2_MULT} ${XYZFILE}"
done

# =============================================================================
# 3. EOM-CCSD
# =============================================================================
echo ""
echo "--- 3. EOM-CCSD ---"
for ENTRY in "${EOM_BASIS[@]}"; do
    B_ID=$(echo "$ENTRY" | cut -d: -f1)
    B_EOM=$(echo "$ENTRY" | cut -d: -f2)

    assign_basis_logic "$B_EOM"

    for NROOTS in "${EOM_NROOTS_LIST[@]}"; do
        EOM_DIR="eom-ccsd_${NROOTS}r_${B_ID}"
        EOM_INP="${EOM_DIR}/${EOM_DIR}.inp"

        write_inp "$EOM_DIR" "$EOM_INP" "! EOM-CCSD ${INP_BASIS_LINE} AutoAux TightSCF
${INP_BASIS_BLOCK}

%maxcore ${EOM_MAXCORE}

%pal
 nprocs ${EOM_NPROCS}
end

%mdci
 nroots ${NROOTS}
end

%output
   print[p_mos] 1
   print[p_basis] 2
end

* xyzfile ${EOM_CHARGE} ${EOM_MULT} ${XYZFILE}"
    done
done

# =============================================================================
# 4. CASSCF + NEVPT2
# =============================================================================
echo ""
echo "--- 4. CASSCF + NEVPT2 ---"
for ENTRY in "${CAS_BASIS[@]}"; do
    B_ID=$(echo "$ENTRY" | cut -d: -f1)
    B_CAS=$(echo "$ENTRY" | cut -d: -f2)
    MP2_DIR="${BASENAME}_mp2_${B_ID}"

    assign_basis_logic "$B_CAS"

    for SPACE in "${CAS_ACTIVE_SPACES[@]}"; do
        NELS=$(echo "$SPACE" | cut -d, -f1)
        NORBS=$(echo "$SPACE" | cut -d, -f2)

        for NROOTS in "${CAS_NROOTS_LIST[@]}"; do
            CAS_DIR="${BASENAME}_casscf_${NELS}e_${NORBS}o_${NROOTS}r_${B_ID}"
            CAS_NAME="${BASENAME}_cas_${NELS}e_${NORBS}o_${NROOTS}r_${B_ID}"
            CAS_INP="${CAS_DIR}/${CAS_NAME}.inp"

            write_inp "$CAS_DIR" "$CAS_INP" "! ${INP_BASIS_LINE} nofrozencore AutoAux RI-JK conv ri-nevpt2 moread
${INP_BASIS_BLOCK}

%moinp \"${MP2_DIR}/${BASENAME}_mp2_${B_ID}.mp2nat\"

%maxcore ${CAS_MAXCORE}

%pal
 nprocs ${CAS_NPROCS}
end

%scf
 MaxIter 500
 LShift 0.5
end

%casscf
 nel ${NELS}
 norb ${NORBS}
 mult ${CAS_MULT}
 nroots ${NROOTS}
 orbstep SuperCI
 switchstep diis
 switchconv = 0.01
 trafostep ri
 PTMethod sc_nevpt2
 MaxIter 180
end

%output
   print[p_mos] 1
   print[p_basis] 2
end

* xyzfile ${CAS_CHARGE} ${CAS_MULT_SYS} ${XYZFILE}"
        done
    done
done

# =============================================================================
# 5. CASSCF LINEAR RESPONSE
# =============================================================================
echo ""
echo "--- 5. CASSCF LINEAR RESPONSE ---"
for ENTRY in "${CASLR_BASIS[@]}"; do
    B_ID=$(echo "$ENTRY" | cut -d: -f1)
    B_CASLR=$(echo "$ENTRY" | cut -d: -f2)
    MP2_DIR="${BASENAME}_mp2_${B_ID}"

    assign_basis_logic "$B_CASLR"

    for SPACE in "${CASLR_ACTIVE_SPACES[@]}"; do
        NELS=$(echo "$SPACE" | cut -d, -f1)
        NORBS=$(echo "$SPACE" | cut -d, -f2)

        for NROOTS in "${LR_NROOTS_LIST[@]}"; do
            CASLR_DIR="${BASENAME}_casscf_lr_${NELS}e_${NORBS}o_${NROOTS}r_${B_ID}"
            CASLR_INP="${CASLR_DIR}/${CASLR_DIR}.inp"

            write_inp "$CASLR_DIR" "$CASLR_INP" "! ${INP_BASIS_LINE} TightSCF NoFrozenCore AutoAux moread
${INP_BASIS_BLOCK}

%moinp \"${MP2_DIR}/${BASENAME}_mp2_${B_ID}.mp2nat\"

%maxcore ${CASLR_MAXCORE}

%pal
 nprocs ${CASLR_NPROCS}
end

%scf
 MaxIter 500
 LShift 0.5
end

%casscf
 nel        ${NELS}
 norb       ${NORBS}
 mult       ${CAS_MULT}
 nroots     ${CASLR_REF_NROOTS}
 TrafoStep  RI
 OrbStep    SuperCI
 SwitchStep DIIS
 SwitchConv 0.01
 MaxIter    200
 gtol       1e-6
 etol       1e-10
end

%mcrpa
 NRoots             ${NROOTS}
 TolR               1e-5
 TolLDP             1e-5
 MaxRed             200
 MaxIter            150
 TDA                false
 DoDipoleLength     true
 DoDipoleVelocity   true
end

%output
   print[p_mos] 1
   print[p_basis] 2
end

* xyzfile ${CASLR_CHARGE} ${CASLR_MULT_SYS} ${XYZFILE}"
        done
    done
done

# =============================================================================
# 6. SYMMETRY (ALLIRR)
# =============================================================================
if [ ${#SYM_ALLIRR[@]} -gt 0 ]; then
    echo ""
    echo "--- 6. SYMMETRY (ALLIRR) ---"
    for ENTRY in "${ALLIRR_BASIS[@]}"; do
        B_ID=$(echo "$ENTRY" | cut -d: -f1)
        B_ALLIRR=$(echo "$ENTRY" | cut -d: -f2)
        MP2_DIR="${BASENAME}_mp2_${B_ID}"

        assign_basis_logic "$B_ALLIRR"

        for SPACE in "${ALLIRR_ACTIVE_SPACES[@]}"; do
            NELS=$(echo "$SPACE" | cut -d, -f1)
            NORBS=$(echo "$SPACE" | cut -d, -f2)

            for SYM_ENTRY in "${SYM_ALLIRR[@]}"; do
                SYM_IRREPS=$(echo "$SYM_ENTRY" | cut -d: -f1)
                SYM_MULTS=$(echo  "$SYM_ENTRY" | cut -d: -f2)
                SYM_NROOTS=$(echo "$SYM_ENTRY" | cut -d: -f3)

                NR_TOTAL=$(echo "$SYM_NROOTS" | tr ',' '\n' | awk '{s+=$1} END{print s}')
                IRREP_TAG=$(echo "$SYM_IRREPS" | tr -d ',')

                CAS_DIR="${BASENAME}_casscf_${NELS}e_${NORBS}o_allirr${IRREP_TAG}_${NR_TOTAL}r_${B_ID}"
                CAS_NAME="${BASENAME}_cas_${NELS}e_${NORBS}o_allirr${IRREP_TAG}_${NR_TOTAL}r_${B_ID}"
                CAS_INP="${CAS_DIR}/${CAS_NAME}.inp"

                write_inp "$CAS_DIR" "$CAS_INP" "! ${INP_BASIS_LINE} nofrozencore AutoAux RI-JK conv ri-nevpt2 moread usesym
${INP_BASIS_BLOCK}

%moinp \"${MP2_DIR}/${BASENAME}_mp2_${B_ID}.mp2nat\"

%maxcore ${ALLIRR_MAXCORE}

%pal
 nprocs ${ALLIRR_NPROCS}
end

%scf
 MaxIter 500
 LShift 0.5
end

%casscf
 nel ${NELS}
 norb ${NORBS}
 mult ${SYM_MULTS}
 irrep ${SYM_IRREPS}
 nroots ${SYM_NROOTS}
 orbstep SuperCI
 switchstep diis
 switchconv = 0.01
 trafostep ri
 PTMethod sc_nevpt2
 MaxIter 180
end

%output
   print[p_mos] 1
   print[p_basis] 2
end

* xyzfile ${ALLIRR_CHARGE} ${ALLIRR_MULT_SYS} ${XYZFILE}"
            done
        done
    done
fi

echo ""
echo "============================================="
echo " PROCESS COMPLETED "
echo "============================================="
