# Como Compilar para Windows a partir do macOS

Existem 3 opções principais para compilar o servidor TFS para Windows (.exe) a partir do macOS:

## Opção 1: GitHub Actions (RECOMENDADO - Mais Fácil)

Esta é a opção mais simples e não requer instalação de software adicional.

### Passos:

1. **Criar um repositório no GitHub** (se ainda não tiver):
   - Acesse https://github.com
   - Crie um novo repositório
   - Faça upload do código ou use `git push`

2. **O workflow já está configurado**:
   - O arquivo `.github/workflows/build-windows.yml` já foi criado
   - Ele compila automaticamente para Windows quando você faz push

3. **Executar o build**:
   - Vá para a aba "Actions" no seu repositório GitHub
   - Clique em "Build Windows Executable"
   - Clique em "Run workflow"
   - Aguarde a compilação (pode levar 10-20 minutos)

4. **Baixar o executável**:
   - Após a compilação, vá em "Artifacts"
   - Baixe o arquivo `tfs-windows-x64`
   - Extraia e você terá o `tfs.exe`

## Opção 2: VM Windows (Mais Controle)

Se você tem uma VM Windows (Parallels, VMware, VirtualBox):

### Passos:

1. **Instalar Visual Studio 2022 Community** na VM Windows
   - Baixe de: https://visualstudio.microsoft.com/downloads/
   - Instale com componentes C++

2. **Instalar vcpkg**:
   ```powershell
   git clone https://github.com/Microsoft/vcpkg
   cd vcpkg
   .\bootstrap-vcpkg.bat
   .\vcpkg integrate install
   ```

3. **Instalar dependências** (x64):
   ```powershell
   .\vcpkg install --triplet x64-windows boost-iostreams boost-asio boost-system boost-filesystem boost-variant boost-lockfree luajit libmariadb pugixml cryptopp fmt
   ```

4. **Compilar**:
   ```powershell
   cd C:\caminho\para\SabrehavenServer-master
   mkdir build
   cd build
   cmake .. -DCMAKE_TOOLCHAIN_FILE=C:\vcpkg\scripts\buildsystems\vcpkg.cmake -DCMAKE_BUILD_TYPE=Release
   cmake --build . --config Release
   ```

5. **O executável estará em**: `build\Release\tfs.exe`

## Opção 3: Cross-compilation com MXE (Avançado)

Esta opção permite compilar diretamente no macOS, mas é mais complexa:

### Passos:

1. **Instalar MXE**:
   ```bash
   git clone https://github.com/mxe/mxe.git
   cd mxe
   ```

2. **Compilar toolchain** (pode levar horas):
   ```bash
   make MXE_TARGETS=x86_64-w64-mingw32.static \
        boost luajit mariadb pugixml cryptopp
   ```

3. **Configurar e compilar**:
   ```bash
   export PATH=$(pwd)/usr/bin:$PATH
   cd /caminho/para/SabrehavenServer-master
   mkdir build-windows
   cd build-windows
   cmake .. -DCMAKE_TOOLCHAIN_FILE=../mxe/usr/x86_64-w64-mingw32.static/share/cmake/mxe-conf.cmake
   make
   ```

## Recomendação

**Use a Opção 1 (GitHub Actions)** - É a mais simples, não requer instalação de software pesado, e você pode fazer o build sempre que precisar apenas fazendo push do código.

