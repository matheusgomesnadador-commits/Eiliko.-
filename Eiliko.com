    }

    function toggleSleep() {
        stats.isSleeping = !stats.isSleeping;
        const screen = document.getElementById('screen');
        const btn = document.getElementById('sleepBtn');

        if (stats.isSleeping) {
            screen.classList.add('night-mode');
            btn.innerText = "☀️ Acordar Liko";
            say("Entrando em modo de economia de energia... Zzz...");
        } else {
            screen.classList.remove('night-mode');
            btn.innerText = "💤 Modo Repouso (Dormir)";
            say("Bom dia! Sistemas reiniciados e prontos!");
        }
        updateUI();
    }

    function heal(item, amount, cost) {
        if (stats.bolts < cost) return say("Sem Bolts suficientes para comprar esse reparo!");
        stats.bolts -= cost;
        stats.health += amount;
        say(`Ufa! ${item} aplicado. Meus circuitos estão muito melhores!`);
        updateUI();
    }

    function checkDiagnosis() {
        if (stats.health > 80) say("Diagnóstico: 100% operacional! Nenhum vírus detectado.");
        else if (stats.health > 40) say("Diagnóstico: Pequenas falhas no sistema. Um antivírus cairia bem.");
        else say("ALERTA: Sistema crítico! Preciso de remédio urgente!");
    }

    function talk(topic) {
        if (stats.isSleeping) return say("Zzz... Falando dormindo... bip...");
        stats.happy += 3;
        
        if (topic === 'piada') {
            const piadas = [
                "O que um robô disse para o outro? Você tem um parafuso a menos!",
                "Por que o computador foi ao médico? Porque estava com um vírus!",
                "Qual é a comida favorita dos robôs? Micro-chips!"
            ];
            say(piadas[Math.floor(Math.random() * piadas.length)]);
        } else if (topic === 'sentimento') {
            if (stats.hunger < 30) say("Estou com muita fome... minha bateria está fraca.");
            else if (stats.clean < 30) say("Estou meio empoeirado, preciso de um banho de óleo!");
            else if (stats.happy > 70) say("Estou super feliz por ter você cuidando de mim!");
            else say("Estou bem, mas a gente podia brincar um pouco!");
        } else if (topic === 'elogio') {
            stats.happy += 10;
            say("Awn! Meus circuitos até esquentaram de vergonha! Obrigado! 😊");
        } else if (topic === 'curiosidade') {
            say("Sabia que a palavra 'Robô' vem do tcheco 'Robota', que significa trabalho?");
        }
        updateUI();
    }

    function changeColor(color) {
        document.documentElement.style.setProperty('--accent', color);
        say("Uau! Gostei dessa nova cor nos meus LEDs!");
    }

    function resetGame() {
        stats = { hunger: 80, happy: 80, clean: 80, health: 100, bolts: 50, isSleeping: false };
        document.getElementById('screen').classList.remove('night-mode');
        say("Memória reiniciada! Olá, eu sou o Liko!");
        updateUI();
    }

    // Relógio do Tamagotchi (a cada 4 segundos os status mudam)
    setInterval(() => {
        if (stats.isSleeping) {
            stats.health += 2;
            stats.hunger -= 1;
        } else {
            stats.hunger -= 2;
            stats.happy -= 1;
            stats.clean -= 1;

            if (stats.hunger === 0 || stats.clean === 0) {
                stats.health -= 3;
            }
        }
        updateUI();
    }, 4000);

    // Inicializar
    updateUI();
</script>

</body>
</html>
