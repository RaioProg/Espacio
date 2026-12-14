async function enviar(accion) {
    // URLSearchParams hace que PHP reciba los datos en $_POST
    const datos = new URLSearchParams({ accion, nick: usuario.value, contrasena: clave.value });
    const respuesta = await fetch('process.php', { method: 'POST', body: datos });
    alert(await respuesta.text());
}