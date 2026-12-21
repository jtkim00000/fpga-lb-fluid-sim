import numpy as np
from matplotlib import colors, pyplot

plot_every = 50

def distance(x1, y1, x2, y2):
    return np.sqrt((x2-x1)**2 + (y2-y1)**2)

def main():
    Nx = 400 # grid
    Ny = 100
    tau = 0.53 # relaxation time; lattice viscosity = (tau - 0.5) / 3
    Nt = 30000 # num iterations

    NL = 9 # num lattice velocities
    cxs = np.array([0, 0, 1, 1, 1, 0, -1, -1, -1])
    cys = np.array([0, 1, 1, 0, -1, -1, -1, 0, 1])
    weights = np.array([4/9, 1/9, 1/36, 1/9, 1/36, 1/9, 1/36, 1/9, 1/36])

    # Layout is F[y, x, i]. This tutorial uses +x right and +y down.
    # Direction numbers around a node, as displayed on screen:
    #     6  5  4
    #     7  0  3
    #     8  1  2

    # initial conditions
    F = np.ones([Ny, Nx, NL]) + 0.01 + 0.01 * np.random.randn(Ny, Nx, NL)
    F[:, :, 3] = 2.3 # bias the right-moving population; this is not ux = 2.3

    cylinder = np.full((Ny, Nx), False)

    for y in range(0, Ny):
        for x in range(0, Nx):
            if(distance(Nx//4, Ny//2, x, y) < 13):
                cylinder[y][x] = True

    # initial plotting info
    # General physical speeds (adjust plots based on preferred color scale): 0-0.25
    speed_min = -0.05
    speed_max = 0.28
    cmap = pyplot.get_cmap("inferno").copy() #viridis
    cmap.set_bad("black")
    fig_h = 3.0
    fig_w = fig_h * (Nx / Ny)  # 12.0 x 3.0 inches for a 400x100 grid
    fig, ax = pyplot.subplots(figsize=(fig_w, fig_h))
    ax.axis("off")
    fig.subplots_adjust(left=0, right=1, top=1, bottom=0)

    # One Ny-by-Nx temporary plane for explicit streaming copies.
    stream_x = np.empty((Ny, Nx), dtype=F.dtype)

    # main loop
    for it in range(Nt):

        # The tutorial's boundary copies, one direction at a time.
        F[:, -1, 6] = F[:, -2, 6]
        F[:, -1, 7] = F[:, -2, 7]
        F[:, -1, 8] = F[:, -2, 8]
        F[:, 0, 2] = F[:, 1, 2]
        F[:, 0, 3] = F[:, 1, 3]
        F[:, 0, 4] = F[:, 1, 4]

        # Stream one direction plane at a time: x shift, then y shift.
        # stream_x is separate from F, so source values survive until copied.
        for i in range(NL):
            cx = cxs[i]
            cy = cys[i]

            # Horizontal movement, including the same wraparound as np.roll.
            if cx == 1:
                stream_x[:, 1:] = F[:, :-1, i]
                stream_x[:, 0] = F[:, -1, i]
            elif cx == -1:
                stream_x[:, :-1] = F[:, 1:, i]
                stream_x[:, -1] = F[:, 0, i]
            else:
                stream_x[:, :] = F[:, :, i]

            # Positive cy increases the row index: downward on the plot.
            if cy == 1:
                F[1:, :, i] = stream_x[:-1, :]
                F[0, :, i] = stream_x[-1, :]
            elif cy == -1:
                F[:-1, :, i] = stream_x[1:, :]
                F[-1, :, i] = stream_x[0, :]
            else:
                F[:, :, i] = stream_x[:, :]
        

        # Boolean indexing saves a copy of all nine values at solid nodes.
        bndryF = F[cylinder, :]

        # Density: nine additions arranged as an explicit adder tree.
        rho = (
            ((F[:, :, 0] + F[:, :, 1]) + (F[:, :, 2] + F[:, :, 3]))
            + ((F[:, :, 4] + F[:, :, 5]) + (F[:, :, 6] + F[:, :, 7]))
            + F[:, :, 8]
        )

        # Momentum: directions 2, 3, 4 point right; 6, 7, 8 point left.
        momentum_x = (
            (F[:, :, 2] + F[:, :, 3])
            + (F[:, :, 4] - (F[:, :, 6] + F[:, :, 7]))
            - F[:, :, 8]
        )

        # Directions 1, 2, 8 point down; 4, 5, 6 point up.
        momentum_y = (
            (F[:, :, 1] + F[:, :, 2])
            - ((F[:, :, 4] + F[:, :, 5]) + F[:, :, 6])
            + F[:, :, 8]
        )

        ux = momentum_x / rho
        uy = momentum_y / rho

        # The same opposite-direction permutation, with every connection shown.
        # Read from the saved copy so one write cannot overwrite another source.
        F[cylinder, 0] = bndryF[:, 0]
        F[cylinder, 1] = bndryF[:, 5]
        F[cylinder, 2] = bndryF[:, 6]
        F[cylinder, 3] = bndryF[:, 7]
        F[cylinder, 4] = bndryF[:, 8]
        F[cylinder, 5] = bndryF[:, 1]
        F[cylinder, 6] = bndryF[:, 2]
        F[cylinder, 7] = bndryF[:, 3]
        F[cylinder, 8] = bndryF[:, 4]
        ux[cylinder] = 0
        uy[cylinder] = 0

        # collisions
        Feq = np.zeros(F.shape)
        for i in range(NL):
            cx = cxs[i]
            cy = cys[i]
            w = weights[i]
            cu = cx * ux + cy * uy
            u2 = ux**2 + uy**2
            Feq[:, :, i] = rho * w * (1 + 3 * cu + 4.5 * cu**2 - 1.5 * u2)

        F = F - (1/tau) * (F - Feq)
        
        # Plotting
        if it % plot_every == 0:
            if not pyplot.fignum_exists(fig.number):
                break

            speed = np.sqrt(ux**2 + uy**2)
            speed[cylinder] = np.nan
            ax.clear()
            ax.imshow(
                speed,
                cmap=cmap,
                interpolation="nearest",
                aspect="equal",
                vmin=speed_min,
                vmax=speed_max,
            )
            ax.axis("off")
            fig.subplots_adjust(left=0, right=1, top=1, bottom=0)
            pyplot.pause(0.05)

    pyplot.close("all")

if __name__ == "__main__":
    main()