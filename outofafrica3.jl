using Agents
using Random
using CairoMakie

# --- PART 1: GENERATE & ROTATE MAP ---

function generate_world(; dims=(120, 120))
    land_mask = zeros(Bool, dims)
    w, h = dims
    rng = MersenneTwister(123)
    
    # --- Drawing Helpers ---
    function draw_blob!(mask, cx, cy, main_radius, roughness=3)
        for i in 1:w, j in 1:h
            if (i - cx)^2 + (j - cy)^2 <= main_radius^2
                mask[i, j] = true
            end
        end
        # Organic bumps
        for _ in 1:roughness
            angle = rand(rng) * 2π
            dist = main_radius * 0.8
            bx = cx + round(Int, cos(angle) * dist)
            by = cy + round(Int, sin(angle) * dist)
            r_small = rand(rng, 3:7)
            for i in 1:w, j in 1:h
                if (i - bx)^2 + (j - by)^2 <= r_small^2 && checkbounds(Bool, mask, i, j)
                    mask[i, j] = true
                end
            end
        end
    end

    function draw_bridge!(mask, x1, y1, x2, y2)
        steps = 100
        for t in 0:steps
            ratio = t / steps
            px = x1 + (x2 - x1) * ratio
            py = y1 + (y2 - y1) * ratio
            wiggle = sin(t * 0.1) * 2 
            ix, iy = round(Int, px + wiggle), round(Int, py)
            if checkbounds(Bool, mask, ix, iy)
                mask[ix, iy] = true
                mask[ix+1, iy] = true
            end
        end
    end

    # --- Draw Original Shape (Bottom-Left Origin) ---
    # Continent A (Africa-like)
    draw_blob!(land_mask, 35, 45, 14, 10)
    draw_blob!(land_mask, 35, 25, 10, 8)
    original_start = (35, 35)

    # Continent B (Eurasia-like)
    draw_blob!(land_mask, 65, 85, 12, 12)
    draw_blob!(land_mask, 90, 85, 14, 12)

    # Continent C (Americas-like)
    draw_blob!(land_mask, 110, 60, 8, 5)
    draw_blob!(land_mask, 105, 45, 9, 5)

    # Bridges
    draw_bridge!(land_mask, 35, 59, 65, 80)
    draw_bridge!(land_mask, 90, 85, 110, 60)

    # --- APPLY 180° ROTATION ---
    
    # 1. Rotate the boolean matrix
    rotated_mask = rot180(land_mask)
    
    # 2. Rotate the start coordinate
    # Formula: New_X = Width - Old_X + 1
    new_start_x = w - original_start[1] + 1
    new_start_y = h - original_start[2] + 1
    rotated_start = (new_start_x, new_start_y)

    return rotated_mask, rotated_start
end

# Generate the rotated map
fictive_map, start_coords = generate_world()
println("Map Rotated 180°! New Start Position: ", start_coords)


# --- PART 2: AGENT LOGIC (LAZY) ---

@agent struct Human(GridAgent{2}) end

function agent_step!(agent, model)
    neighbors = nearby_positions(agent, model)
    valid_neighbors = filter(pos -> 
        isempty(pos, model) && model.land_mask[pos...], 
        collect(neighbors)
    )

    if !isempty(valid_neighbors)
        target = rand(abmrng(model), valid_neighbors)
        roll = rand(abmrng(model))
        
        # Probabilities
        if roll < model.prob_birth
            add_agent!(target, Human, model)
        elseif roll < (model.prob_birth + model.prob_move)
            move_agent!(agent, target, model)
        end
    end
end


# --- PART 3: INITIALIZATION ---

function initialize_model(; 
    map_matrix = fictive_map, 
    start_pos = start_coords, # Now uses the rotated coordinate
    prob_birth = 0.08, 
    prob_move = 0.12, 
    seed = 42
)
    dims = size(map_matrix)
    rng = MersenneTwister(seed)
    space = GridSpace(dims)
    
    properties = Dict(
        :prob_birth => prob_birth,
        :prob_move => prob_move,
        :land_mask => map_matrix
    )

    model = StandardABM(
        Human, space; 
        agent_step! = agent_step!, 
        properties = properties, 
        rng = rng
    )

    # Add agent at the new rotated position
    add_agent!(start_pos, Human, model)
    
    return model
end


# --- PART 4: VISUALIZATION ---

model = initialize_model()

abmvideo(
    "out_of_africa_rotated.mp4", 
    model;
    agent_color = :red,
    agent_size = 6,
    heatarray = :land_mask, 
    heatkwargs = (colormap = [:black, :white], colorrange = (0, 1)),
    frames = 1200,   
    dt = 1,          
    framerate = 30
)