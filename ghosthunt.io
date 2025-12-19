<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Ghosthunt.io | Official</title>
    <style>
        :root { --ghost-white: #f0f0f0; --rare-blue: #3498db; --legend-gold: #f1c40f; --admin-red: #e74c3c; }
        body { margin: 0; background: #0a0a0a; color: white; font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; overflow: hidden; }
        
        /* UI Layers */
        #ui-layer { position: absolute; width: 100%; height: 100%; pointer-events: none; z-index: 10; }
        .menu { pointer-events: auto; background: rgba(0,0,0,0.9); padding: 30px; border-radius: 15px; position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); text-align: center; border: 2px solid #333; width: 300px; }
        
        /* HUD */
        #hud { position: absolute; top: 20px; left: 20px; pointer-events: auto; }
        .stat-box { background: rgba(255,255,255,0.1); padding: 10px 20px; border-radius: 8px; margin-bottom: 5px; border-left: 4px solid var(--rare-blue); }
        
        /* Admin Panel */
        #admin-panel { position: absolute; bottom: 20px; right: 20px; background: rgba(231, 76, 60, 0.2); border: 1px solid var(--admin-red); padding: 15px; display: none; pointer-events: auto; }
        
        /* Game Elements */
        #game-canvas { display: block; background: radial-gradient(circle, #1b2735 0%, #090a0f 100%); }
        button { cursor: pointer; padding: 10px; border: none; border-radius: 5px; font-weight: bold; transition: 0.3s; margin: 5px; }
        .btn-play { background: var(--rare-blue); color: white; width: 100%; }
        .btn-upgrade { background: #27ae60; color: white; }
    </style>
</head>
<body>

    <div id="ui-layer">
        <div id="login-menu" class="menu">
            <h1>GHOSTHUNT.IO</h1>
            <input type="text" id="username" placeholder="Username" style="width:90%; padding:10px; margin-bottom:10px;"><br>
            <input type="password" id="password" placeholder="Password" style="width:90%; padding:10px; margin-bottom:10px;"><br>
            <button class="btn-play" onclick="login()">ENTER GAME</button>
            <p style="font-size: 12px; color: #666;">Admin? Use your secret credentials.</p>
        </div>

        <div id="hud" style="display:none;">
            <div class="stat-box">MONEY: $<span id="money-display">0</span></div>
            <div class="stat-box">VACUUM: LVL <span id="v-lvl">1</span></div>
            <button class="btn-upgrade" onclick="buyUpgrade()">Upgrade Vacuum ($100)</button>
        </div>

        <div id="admin-panel" class="menu" style="transform: none; top: auto; left: auto; position: fixed; bottom: 20px; right: 20px; width: 200px;">
            <h4 style="color: var(--admin-red); margin-top:0;">ADMIN CONSOLE</h4>
            <button onclick="spawnGhost('legendary')">Spawn Legend</button>
            <button onclick="ghosts = []">Clear Map</button>
            <button onclick="money += 10000; updateUI();">Add $10k</button>
        </div>
    </div>

    <canvas id="game-canvas"></canvas>

    <script>
        const canvas = document.getElementById('game-canvas');
        const ctx = canvas.getContext('2d');
        canvas.width = window.innerWidth;
        canvas.height = window.innerHeight;

        // Game State
        let gameActive = false;
        let money = 0;
        let vacuumLevel = 1;
        let isAdmin = false;
        let ghosts = [];
        let player = { x: canvas.width/2, y: canvas.height/2, size: 20 };

        // 1. LOGIN SYSTEM
        function login() {
            const user = document.getElementById('username').value;
            const pass = document.getElementById('password').value;

            if (user === "Admin" && pass === "Admin243224") {
                isAdmin = true;
                document.getElementById('admin-panel').style.display = 'block';
                alert("Admin Access Granted. Ghost tools unlocked.");
            }

            document.getElementById('login-menu').style.display = 'none';
            document.getElementById('hud').style.display = 'block';
            gameActive = true;
            spawnInitialGhosts();
        }

        // 2. GHOST SYSTEM
        function spawnGhost(rarity = 'common') {
            const types = {
                common: { color: 'white', val: 10, hp: 1 },
                rare: { color: '#3498db', val: 50, hp: 2 },
                legendary: { color: '#f1c40f', val: 500, hp: 5 }
            };
            const t = types[rarity];
            ghosts.push({
                x: Math.random() * canvas.width,
                y: Math.random() * canvas.height,
                type: rarity,
                color: t.color,
                value: t.val,
                hp: t.hp,
                floatTarget: Math.random() * Math.PI * 2
            });
        }

        function spawnInitialGhosts() {
            for(let i=0; i<15; i++) spawnGhost('common');
            setInterval(() => { if(gameActive && ghosts.length < 25) spawnGhost('common') }, 3000);
        }

        // 3. UPGRADE SYSTEM
        function buyUpgrade() {
            if (money >= 100) {
                money -= 100;
                vacuumLevel++;
                updateUI();
            } else {
                alert("Not enough money!");
            }
        }

        function updateUI() {
            document.getElementById('money-display').innerText = money;
            document.getElementById('v-lvl').innerText = vacuumLevel;
        }

        // 4. CORE ENGINE
        canvas.addEventListener('mousemove', (e) => {
            player.x = e.clientX;
            player.y = e.clientY;
        });

        canvas.addEventListener('mousedown', () => {
            if(!gameActive) return;
            // Capture logic
            ghosts = ghosts.filter(g => {
                let dist = Math.hypot(g.x - player.x, g.y - player.y);
                if (dist < (30 + vacuumLevel * 5)) {
                    money += g.value;
                    updateUI();
                    return false;
                }
                return true;
            });
        });

        function draw() {
            ctx.clearRect(0, 0, canvas.width, canvas.height);
            if(!gameActive) {
                requestAnimationFrame(draw);
                return;
            }

            // Draw Ghosts
            ghosts.forEach(g => {
                g.x += Math.cos(g.floatTarget) * 0.5;
                g.y += Math.sin(g.floatTarget) * 0.5;
                
                ctx.shadowBlur = 15;
                ctx.shadowColor = g.color;
                ctx.fillStyle = g.color;
                ctx.beginPath();
                ctx.arc(g.x, g.y, 12, 0, Math.PI * 2);
                ctx.fill();
                ctx.shadowBlur = 0;
            });

            // Draw Vacuum Range
            ctx.strokeStyle = isAdmin ? 'rgba(231, 76, 60, 0.5)' : 'rgba(52, 152, 219, 0.3)';
            ctx.lineWidth = 2;
            ctx.beginPath();
            ctx.arc(player.x, player.y, 30 + vacuumLevel * 5, 0, Math.PI * 2);
            ctx.stroke();

            requestAnimationFrame(draw);
        }

        draw();
    </script>
</body>
</html>
