using Agents
using Random
using CairoMakie

# --- PART 1: GENERATE FICTIVE MAP ---

function generate_world(; dims=(100, 100))
    # 1. Start with an empty ocean (all false)
    land_mask = zeros(Bool, dims)
    w, h = dims
    
    # Helper to draw a circle (Continent)
    function draw_continent!(mask, center_x, center_y, radius)
        for i in 1:w, j in 1:h
            # Check distance from center
            if (i - center_x)^2 + (j - center_y)^2 <= radius^2
                mask[i, j] = true
            end
        end
    end

    # Helper to draw a bridge (Rectangle)
    function draw_bridge!(mask, x1, y1, x2, y2, thickness)
        # Simple straight line logic
        min_x, max_x = min(x1, x2), max(x1, x2)
        min_y, max_y = min(y1, y2), max(y1, y2)
        for i in min_x:max_x, j in min_y:max_y
            if abs(j - y1) < thickness || abs(i - x1) < thickness
                 mask[i, j] = true
            end
        end
    end

    # --- DEFINE GEOMETRY ---
    
    # Continent 1 (Bottom Left - "Origin")
    c1_pos = (25, 25)
    draw_continent!(land_mask, c1_pos[1], c1_pos[2], 18)

    # Continent 2 (Center - "The Hub")
    c2_pos = (50, 60)
    draw_continent!(land_mask, c2_pos[1], c2_pos[2], 15)

    # Continent 3 (Top Right - "The New World")
    c3_pos = (85, 85)
    draw_continent!(land_mask, c3_pos[1], c3_pos[2], 12)

    # Bridge 1 -> 2
    # Draw a line from (25,25) to (50,60) roughly
    # We cheat and just draw a block for simplicity
    land_mask[25:50, 25:30] .= true # Horizontal part
    land_mask[45:50, 25:60] .= true # Vertical part connection

    # Bridge 2 -> 3
    land_mask[50:85, 58:62] .= true # Long horizontal bridge
    land_mask[80:85, 60:85] .= true # Vertical connector

    return land_mask, c1_pos
end

# Generate the map and get the starting center
fictive_map, start_coords = generate_world()

println("Map Generated! Dimensions: ", size(fictive_map))

# --- PART 2: AGENT LOGIC (LAZY / SLOW) ---

@agent struct Human(GridAgent{2}) end

function agent_step!(agent, model)
    # 1. Identify neighbors
    neighbors = nearby_positions(agent, model)
    
    # 2. Filter: Must be Empty AND Land
    valid_neighbors = filter(pos -> 
        isempty(pos, model) && model.land_mask[pos...], 
        collect(neighbors)
    )

    if !isempty(valid_neighbors)
        target = rand(abmrng(model), valid_neighbors)
        roll = rand(abmrng(model))
        
        # PROBABILITIES (Adjusted for nice visual flow)
        # 8% chance to Reproduce
        if roll < model.prob_birth
            add_agent!(target, Human, model)
            
        # 12% chance to Move (Migration)
        elseif roll < (model.prob_birth + model.prob_move)
            move_agent!(agent, target, model)
            
        # 80% chance to Do Nothing (Slows down the video)
        end
    end
end

# --- PART 3: INITIALIZATION ---

function initialize_model(; 
    map_matrix = fictive_map, 
    start_pos = start_coords,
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

    # Place first agent at the center of Continent 1
    add_agent!(start_pos, Human, model)
    
    return model
end

# --- PART 4: VISUALIZATION ---

model = initialize_model()

abmvideo(
    "multi_continent_expansion.mp4", 
    model;
    
    # Visuals
    agent_color = :red,
    agent_size = 6, # Slightly bigger to see them better
    
    # The Background Map
    heatarray = :land_mask, 
    heatkwargs = (colormap = [:black, :white], colorrange = (0, 1)),
    
    # Time Settings
    frames = 1200,   # Long enough to cross all bridges
    dt = 1,          # Record every step
    framerate = 30
)