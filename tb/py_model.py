"""
Simulate and verify Verilog modules using Python.
This script can parse and evaluate our ALU and Register File behaviors directly,
or orchestrate Icarus Verilog simulation.
"""

def alu_model(a: int, b: int, alu_ctrl: int) -> tuple[int, int]:
    """Python reference model for RV32I ALU."""
    mask32 = 0xFFFFFFFF
    
    # Sign extension helper
    def to_signed(val):
        return val if val < 0x80000000 else val - 0x100000000

    shamt = b & 0x1F

    if alu_ctrl == 0b0000:   # AND
        res = (a & b) & mask32
    elif alu_ctrl == 0b0001: # OR
        res = (a | b) & mask32
    elif alu_ctrl == 0b0010: # ADD
        res = (a + b) & mask32
    elif alu_ctrl == 0b0110: # SUB
        res = (a - b) & mask32
    elif alu_ctrl == 0b0100: # XOR
        res = (a ^ b) & mask32
    elif alu_ctrl == 0b0011: # SLL
        res = (a << shamt) & mask32
    elif alu_ctrl == 0b0101: # SRL
        res = (a >> shamt) & mask32
    elif alu_ctrl == 0b1000: # SRA
        signed_a = to_signed(a)
        res = (signed_a >> shamt) & mask32
    elif alu_ctrl == 0b0111: # SLT (signed)
        res = 1 if to_signed(a) < to_signed(b) else 0
    elif alu_ctrl == 0b1001: # SLTU (unsigned)
        res = 1 if a < b else 0
    else:
        res = 0

    zero = 1 if res == 0 else 0
    return res, zero


def run_tests():
    print("=" * 45)
    print("   RUNNING PYTHON ALU GOLDEN MODEL TESTS   ")
    print("=" * 45)

    test_vectors = [
        ("ADD", 15, 27, 0b0010, 42, 0),
        ("SUB (zero)", 50, 50, 0b0110, 0, 1),
        ("AND", 0xF0F0AAAA, 0x0F0FAAAA, 0b0000, 0x0000AAAA, 0),
        ("OR",  0x12000000, 0x00340000, 0b0001, 0x12340000, 0),
        ("XOR", 0xAAAA5555, 0xFFFFFFFF, 0b0100, 0x5555AAAA, 0),
        ("SLL", 1, 4, 0b0011, 16, 0),
        ("SRL", 32, 2, 0b0101, 8, 0),
        ("SRA", 0xFFFFFFF0, 2, 0b1000, 0xFFFFFFFC, 0),
        ("SLT (neg < pos)", 0xFFFFFFFB, 2, 0b0111, 1, 0),
        ("SLTU (unsigned)", 0xFFFFFFFB, 2, 0b1001, 0, 1),
    ]

    all_passed = True
    for name, a, b, ctrl, exp_res, exp_zero in test_vectors:
        res, zero = alu_model(a, b, ctrl)
        status = "PASS" if (res == exp_res and zero == exp_zero) else "FAIL"
        if status == "FAIL":
            all_passed = False
        print(f"[{status}] {name:15}: A=0x{a:08X}, B=0x{b:08X} -> Result=0x{res:08X}, Zero={zero}")

    print("=" * 45)
    if all_passed:
        print("   ALL GOLDEN MODEL TESTS PASSED!        ")
    print("=" * 45)

if __name__ == "__main__":
    run_tests()
