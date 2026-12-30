"""Isolated package/simulator smoke; not a Nexus optimization or hardware test."""
from importlib.metadata import version

from qiskit import QuantumCircuit
from qiskit_aer import AerSimulator


expected = {
    "qiskit": "0.43.0",
    "qiskit-terra": "0.24.0",
    "qiskit-aer": "0.12.0",
    "qiskit-ibmq-provider": "0.20.2",
    "numpy": "1.23.5",
}
for package, pin in expected.items():
    assert version(package) == pin, (package, version(package), pin)

circuit = QuantumCircuit(1, 1)
circuit.x(0)
circuit.measure(0, 0)
simulator = AerSimulator(method="statevector")
counts = simulator.run(circuit, shots=16, seed_simulator=17).result().get_counts()
assert counts == {"1": 16}, counts
print("PASS: expected package pins and isolated deterministic Aer simulator smoke")
