import numpy as np
import matplotlib.pyplot as plt

# ---------------------------------------
# Simulation parameters
# ---------------------------------------

Nx = 256
Ny = 128

rho_initial = 1.0

tau = 0.8
omega = 1.0 / tau


# ---------------------------------------
# D2Q9 lattice
# ---------------------------------------

cx = np.array([0, 1, 0, -1,  0, 1, -1, -1,  1])
cy = np.array([0, 0, 1,  0, -1, 1,  1, -1, -1])

w = np.array([
    4/9,
    1/9, 1/9, 1/9, 1/9,
    1/36, 1/36, 1/36, 1/36
])


# ---------------------------------------
# Initialize stationary fluid
# ---------------------------------------

f = np.zeros((9, Ny, Nx), dtype=np.float64)

for i in range(9):
    f[i] = w[i] * rho_initial


# ---------------------------------------
# Calculate density
# ---------------------------------------

rho = (
    f[0] + f[1] + f[2]
    + f[3] + f[4] + f[5]
    + f[6] + f[7] + f[8]
)


# ---------------------------------------
# Calculate momentum
# ---------------------------------------

momentum_x = (
    f[1] + f[5] + f[8]
    - f[3] - f[6] - f[7]
)

momentum_y = (
    f[2] + f[5] + f[6]
    - f[4] - f[7] - f[8]
)


# ---------------------------------------
# Calculate velocity
# ---------------------------------------

ux = momentum_x / rho
uy = momentum_y / rho


# ---------------------------------------
# Verify initialization
# ---------------------------------------

print("Lattice shape:", f.shape)
print("Total mass:", np.sum(rho))
print("Average density:", np.mean(rho))
print("Maximum absolute ux:", np.max(np.abs(ux)))
print("Maximum absolute uy:", np.max(np.abs(uy)))

assert np.allclose(rho, 1.0)
assert np.allclose(ux, 0.0)
assert np.allclose(uy, 0.0)


# ---------------------------------------
# Visualize density
# ---------------------------------------

plt.figure(figsize=(12, 6))

plt.imshow(
    rho,
    origin="lower",
    cmap="viridis",
    vmin=0.9,
    vmax=1.1
)

plt.colorbar(label="Density")
plt.title("Initial Fluid Density")
plt.xlabel("X")
plt.ylabel("Y")

plt.show()