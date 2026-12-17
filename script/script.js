const loginBtn = document.getElementById('login-btn');
const registerBtn = document.getElementById('register-btn');


registerBtn.addEventListener('click', async () => {
    const newUsername = document.querySelector('input[name="new_username"]').value;
    const newPassword = document.querySelector('input[name="new_password"]').value;
    const newEmail = document.querySelector('input[name="new_email"]').value;
    const confirmPassword = document.querySelector('input[name="confirm_password"]').value;
    const errorBoxR = document.getElementById('register-error');
    const errorBoxL = document.getElementById('login-error');

    if (newPassword !== confirmPassword) {
        errorBox.textContent = 'Las contraseñas no coinciden';
        return;
    }

    const datos = new FormData();
    datos.append('nick', newUsername);
    datos.append('contrasena', newPassword);
    datos.append('email', newEmail);
    datos.append('accion', 'register');

    try {
        const respuesta = await fetch('process.php', { method: 'POST', body: datos });

        if (!respuesta.ok) {
            throw new Error(`Error HTTP: ${respuesta.status}`);
        }

        const resultado = await respuesta.json();

        if (resultado.ok) {
            errorBoxR.textContent = '';
            window.location.href = 'planeta.html';
        } else {
            errorBoxR.textContent = resultado.error;
        }
    } catch (error) {
        console.error(error);
        errorBoxR.textContent = 'No se pudo conectar con el servidor';
    }
});

async function Login() {
    const email = document.querySelector('input[name="email"]').value.trim();
    const contrasena = document.querySelector('input[name="contrasena"]').value;
    const errorBoxL = document.getElementById('login-error');

    if (email === '' || contrasena === '') {
        errorBoxL.textContent = 'Por favor, complete todos los campos.';
        return;
    }

    const datos = new FormData();
    datos.append('email', email);
    datos.append('contrasena', contrasena);
    datos.append('accion', 'login');

    try {
        const respuesta = await fetch('process.php', { method: 'POST', body: datos });
        if (!respuesta.ok) throw new Error(`Error HTTP: ${respuesta.status}`);

        const resultado = await respuesta.json();

        if (resultado.ok) {
            errorBoxL.textContent = '';
            window.location.href = 'planeta.html';
        } else {
            errorBoxL.textContent = resultado.error;
        }
    } catch (error) {
        console.error(error);
        errorBoxL.textContent = 'No se pudo conectar con el servidor';
    }
}

loginBtn.addEventListener('click', Login);

document.querySelectorAll('.login-form input').forEach(input => {
    input.addEventListener('keydown', (e) => {
        if (e.key === 'Enter') Login();
    });
});