const loginBtn = document.getElementById('login-btn');
const registerBtn = document.getElementById('register-btn');

registerBtn.addEventListener('click', () => {
    let newUsername = document.querySelector('input[name="new_username"]').value;
    let newPassword = document.querySelector('input[name="new_password"]').value;
    let newEmail = document.querySelector('input[name="new_email"]').value;
    let confirmPassword = document.querySelector('input[name="confirm_password"]').value;
    let erorMensaje = document.getElementById('register-error');

    if (newPassword !== confirmPassword) {
        erorMensaje.textContent = 'Passwords do not match';
        return;
    }

    const datos = new FormData();
    datos.append('nick', newUsername);
    datos.append('contrasena', newPassword);
    datos.append('email', newEmail);
    datos.append('accion','register')

    const erorMensaje = await fetch('process.php', { method: 'POST', body: datos });
    try {
        if(!mens.ok){
            throw new Error(`Error HTTP: ${erorMensaje.status}`);
        }

        const erorMensaje = await erorMensaje.json();    
        if (erorMensaje.ok) {
                erorMensaje.textContent = '';
                window.location.href = 'process.php';
        } else {
            erorMensaje.textContent = erorMensaje.error;
        }
    } catch (error) {
        console.error(error);
        erorMensaje.textContent = 'No se pudo conectar con el servidor';
    }
    
});