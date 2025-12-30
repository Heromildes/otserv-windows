# 🪟 Como Gerar Executável Windows (.exe) a partir do macOS

## ✅ Opção Recomendada: GitHub Actions (Mais Fácil)

Esta é a forma mais simples e não requer instalação de software adicional no seu Mac.

### Passo a Passo:

1. **Criar conta no GitHub** (se não tiver):
   - Acesse https://github.com e crie uma conta gratuita

2. **Criar um repositório**:
   - Clique em "New repository"
   - Dê um nome (ex: "sabrehaven-server")
   - Marque como "Private" se quiser
   - Clique em "Create repository"

3. **Fazer upload do código**:
   ```bash
   cd /Users/joseheromildesoliveira/Downloads/SabrehavenServer-master
   git init
   git add .
   git commit -m "Initial commit"
   git branch -M main
   git remote add origin https://github.com/SEU_USUARIO/SEU_REPOSITORIO.git
   git push -u origin main
   ```
   (Substitua SEU_USUARIO e SEU_REPOSITORIO pelos seus valores)

4. **Executar o build**:
   - No GitHub, vá para a aba **"Actions"**
   - Clique em **"Build Windows Executable"** no menu lateral
   - Clique no botão **"Run workflow"** (canto superior direito)
   - Selecione a branch "main"
   - Clique em **"Run workflow"**

5. **Aguardar a compilação**:
   - O processo leva cerca de 10-20 minutos
   - Você verá o progresso em tempo real
   - Quando terminar, verá um ✅ verde

6. **Baixar o executável**:
   - Clique no workflow que acabou de executar
   - Role até a seção **"Artifacts"**
   - Clique em **"tfs-windows-x64"** para baixar
   - Extraia o arquivo ZIP
   - Dentro você encontrará o **`tfs.exe`** pronto para usar!

### Vantagens:
- ✅ Não precisa instalar nada no Mac
- ✅ Compilação automática na nuvem
- ✅ Pode compilar sempre que quiser
- ✅ Funciona em qualquer Mac

---

## 🔄 Alternativa: VM Windows

Se você tem Parallels, VMware ou VirtualBox com Windows:

1. Instale **Visual Studio 2022 Community** na VM
2. Instale **vcpkg**:
   ```powershell
   git clone https://github.com/Microsoft/vcpkg
   cd vcpkg
   .\bootstrap-vcpkg.bat
   .\vcpkg integrate install
   ```
3. Instale dependências:
   ```powershell
   .\vcpkg install --triplet x64-windows boost-iostreams boost-asio boost-system boost-filesystem boost-variant boost-lockfree luajit libmariadb pugixml cryptopp fmt
   ```
4. Compile:
   ```powershell
   cd C:\caminho\para\SabrehavenServer-master
   mkdir build
   cd build
   cmake .. -DCMAKE_TOOLCHAIN_FILE=C:\vcpkg\scripts\buildsystems\vcpkg.cmake -DCMAKE_BUILD_TYPE=Release
   cmake --build . --config Release
   ```
5. O executável estará em `build\Release\tfs.exe`

---

## 📝 Notas Importantes

- O arquivo `.github/workflows/build-windows.yml` já está configurado
- O `CMakeLists.txt` foi ajustado para funcionar no Windows
- O executável gerado será para Windows 64-bit (x64)
- Você precisará das DLLs do Windows junto com o .exe (o vcpkg cuida disso)

---

## ❓ Problemas?

Se o build falhar no GitHub Actions:
1. Verifique os logs na aba "Actions"
2. Certifique-se de que todas as dependências estão listadas
3. Verifique se o código compila localmente no macOS primeiro

