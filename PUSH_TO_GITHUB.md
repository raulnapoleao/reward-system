# Comandos para fazer push do projeto Daily Reward para GitHub

Execute os seguintes comandos no terminal PowerShell dentro da pasta `reward-system-temp`:

```powershell
# Navegar para a pasta do projeto
cd "C:\Users\raul_\OneDrive\Desktop\Silva Client Original\reward-system-temp"

# Inicializar repositório Git
git init

# Adicionar remote
git remote add origin https://github.com/raulnapoleao/reward-system.git

# Adicionar todos os arquivos
git add .

# Fazer commit
git commit -m "Initial commit: Daily Reward System implementation"

# Definir branch main
git branch -M main

# Fazer push
git push -u origin main
```

Se o Git não estiver no PATH, use o caminho completo:

```powershell
# Exemplo com caminho completo do Git
&"C:\Program Files\Git\bin\git.exe" init
&"C:\Program Files\Git\bin\git.exe" remote add origin https://github.com/raulnapoleao/reward-system.git
&"C:\Program Files\Git\bin\git.exe" add .
&"C:\Program Files\Git\bin\git.exe" commit -m "Initial commit: Daily Reward System implementation"
&"C:\Program Files\Git\bin\git.exe" branch -M main
&"C:\Program Files\Git\bin\git.exe" push -u origin main
```
