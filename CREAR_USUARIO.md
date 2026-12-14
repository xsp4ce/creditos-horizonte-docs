# Manual de Usuario: Registro de un Nuevo Cliente

**Sistema:** Créditos Horizonte
**Versión del documento:** 1.0

---

## 1. Propósito de este manual

Este manual explica, paso a paso, cómo registrar un nuevo cliente en el sistema de Créditos Horizonte. Describe la información que se solicita, las condiciones que debe cumplir cada dato y las consideraciones que deben tenerse en cuenta para completar el registro sin inconvenientes.

## 2. ¿Quién puede registrar clientes?

Solo pueden registrar clientes las personas que ingresen al sistema con un perfil de **Administrador** o de **Agente**. Si usted no visualiza la opción para añadir clientes, comuníquese con el administrador del sistema.

## 3. Cómo acceder al registro

1. Ingrese al sistema con su usuario y contraseña.
2. En el menú lateral, seleccione la opción **Clientes**.
3. Presione el botón **AÑADIR CLIENTE**.
4. Se abrirá el formulario de registro.

## 4. Estructura del formulario

El registro está dividido en cinco etapas. En la parte superior de la pantalla se muestran el nombre de la etapa actual y una barra que indica el avance.

| Etapa | Nombre | Contenido |
|---|---|---|
| 1 | Información Personal | Datos personales, documento de identidad, garante, dirección y referencias |
| 2 | Información Laboral | Datos del trabajo del cliente |
| 3 | Información Bancaria | Tarjetas y cuentas bancarias |
| 4 | Información Legal | Carta notarial y carta poder |
| 5 | Comentarios | Observaciones adicionales sobre el cliente |

### Cómo moverse entre etapas

- **Flecha hacia la derecha:** avanza a la siguiente etapa. El sistema revisa primero los datos de la etapa actual; si alguno no es correcto, no permitirá avanzar y mostrará un mensaje en rojo debajo del dato que debe corregirse.
- **Flecha hacia la izquierda:** regresa a la etapa anterior sin perder la información ingresada.
- **Botón de retorno** (solo en la primera etapa): sale del formulario y regresa a la lista de clientes. La información ingresada no se guardará.
- **Botón Enviar** (solo en la última etapa): registra al cliente. Mientras el sistema procesa la información, el botón mostrará el texto *Enviando...*.

Si el registro se completa correctamente, el sistema lo llevará de vuelta a la lista de clientes, donde podrá ver al nuevo cliente. Si ocurre un problema, se mostrará un mensaje en la parte superior del formulario explicando el motivo.

Si al presionar **Enviar** falta completar algún dato obligatorio, el sistema mostrará en la parte superior el mensaje *"Faltan campos obligatorios por llenar."* y lo llevará a la primera etapa que tenga datos por corregir.

---

## 5. Etapa 1: Información Personal

### 5.1 Datos personales

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Apellidos** | Sí | Entre 3 y 100 caracteres. Solo letras y espacios. |
| **Nombres** | Sí | Entre 3 y 100 caracteres. Solo letras y espacios. |
| **Email** | Sí | Entre 3 y 100 caracteres. Debe ser un correo electrónico válido (por ejemplo: nombre@correo.com). |
| **Fecha de nacimiento** | Sí | Se elige desde un calendario. El cliente debe tener 18 años o más. |
| **Número de celular** | Sí | Exactamente 9 números. |
| **Número fijo** | No | Solo números. Máximo 20 números. |

#### Consideraciones sobre nombres y apellidos

- Se permiten letras con tilde (**á, é, í, ó, ú**) y la letra **ñ**, tanto en mayúsculas como en minúsculas.
- No se permiten números ni símbolos (por ejemplo: guiones, puntos, comas, apóstrofos o diéresis como "ü").
- Se pueden escribir varios nombres y apellidos separados por un espacio. Por ejemplo:
  - Nombres: *María de los Ángeles*
  - Apellidos: *De la Cruz Pérez*
- Si se escriben espacios de más (al inicio, al final o varios seguidos entre palabras), el sistema los corregirá automáticamente y dejará un solo espacio entre cada palabra.

#### Consideraciones sobre la fecha de nacimiento

- El sistema calcula la edad tomando como referencia la fecha actual en Perú (hora de Lima).
- Si el cliente aún no ha cumplido 18 años, el sistema mostrará el mensaje: *"El cliente debe tener 18 años o más."* y no permitirá continuar.
- Una persona que cumple 18 años el mismo día del registro ya puede ser registrada.

#### Consideraciones sobre los teléfonos

- Escriba solo los números, sin espacios, guiones, paréntesis ni el prefijo del país (+51).
- Ejemplo de celular válido: *987654321*.
- El número fijo puede dejarse en blanco si el cliente no cuenta con uno.

### 5.2 Documento de identidad

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Tipo de documento** | Sí | Se elige de una lista: DNI, RUC, Pasaporte o Carnet de Extranjería. |
| **Número de documento** | Sí | Solo números. La cantidad exacta de números depende del tipo de documento (ver tabla siguiente). |
| **Dígito de verificación** | Solo para DNI | Un único número (del 0 al 9). |
| **Fecha de emisión** | Sí | Se elige desde un calendario. Debe ser la fecha de hoy o una fecha anterior. |
| **Fecha de vencimiento** | Sí | Se elige desde un calendario. Debe ser una fecha posterior a hoy. |

#### Cantidad de números según el tipo de documento

| Tipo de documento | Cantidad exacta de números |
|---|---|
| DNI (Documento Nacional de Identidad) | 8 |
| RUC (Registro Único de Contribuyentes) | 11 |
| Pasaporte | 9 |
| Carnet de Extranjería | 9 |

#### Consideraciones sobre el número de documento

- Escriba solo los números, sin espacios, puntos ni guiones.
- Si la cantidad de números no coincide con el tipo de documento elegido, el sistema mostrará un mensaje indicando cuántos números debe tener.

#### Consideraciones sobre el dígito de verificación

- Este dato solo aparece en pantalla cuando el tipo de documento elegido es **DNI**. Para los demás tipos de documento no se muestra ni se solicita.
- El dígito de verificación es el número que figura en el DNI junto al número de documento, generalmente separado por un guion.
- Si se ingresa el dígito y luego se cambia el tipo de documento a uno distinto de DNI, el dato se borrará automáticamente.

#### Consideraciones sobre las fechas del documento

- Las fechas se evalúan tomando como referencia la fecha actual en Perú (hora de Lima).
- **Fecha de emisión:**
  - No puede ser una fecha futura.
  - No puede ser anterior a la fecha de nacimiento del cliente.
- **Fecha de vencimiento:**
  - Debe ser, como mínimo, el día de mañana. No se aceptan documentos que vencen hoy ni documentos ya vencidos.
  - Debe ser posterior a la fecha de emisión.
- En el calendario de la fecha de vencimiento solo podrán seleccionarse fechas a partir del día siguiente.

### 5.3 Garante

El garante es una persona que respalda al cliente. Este bloque es **opcional**: puede dejarse vacío si el cliente no cuenta con un garante.

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Garante** | No | Debe ser una persona ya registrada como cliente en el sistema y encontrarse activa. |

#### Cómo seleccionar un garante

1. Presione el campo **Buscar cliente**.
2. Escriba al menos 3 letras del nombre del garante o su número de documento completo.
3. Seleccione a la persona en la lista de resultados. En el campo se mostrarán su número de documento y su nombre completo.
4. Si desea quitar el garante seleccionado, presione el botón con el símbolo **X** ubicado al lado del campo.

#### Consideraciones sobre el garante

- Si la persona que desea asignar como garante aún no está registrada en el sistema, primero debe registrarla como cliente.
- En la búsqueda solo aparecen los clientes activos.
- Un cliente no puede ser su propio garante.
- Si al modificar los datos de un cliente se mantiene el mismo garante que ya tenía asignado, el sistema no volverá a revisar si dicho garante sigue activo.

### 5.4 Dirección

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Departamento** | Sí | Se elige de una lista. |
| **Provincia** | Sí | Se elige de una lista. Solo muestra las provincias del departamento elegido. |
| **Distrito** | Sí | Se elige de una lista. Solo muestra los distritos de la provincia elegida. |
| **Dirección** | Sí | Entre 3 y 250 caracteres. |

#### Consideraciones sobre la dirección

- Seleccione los datos en este orden: primero el departamento, luego la provincia y por último el distrito.
- Si cambia el departamento, la provincia y el distrito se borrarán y deberá elegirlos nuevamente. Del mismo modo, si cambia la provincia, se borrará el distrito.
- En el campo **Dirección** escriba la calle, avenida o jirón, junto con el número, y de ser el caso el departamento, piso o interior. Por ejemplo: *Av. Los Próceres 1234, Dpto. 502*.
- Los espacios al inicio y al final de la dirección se eliminarán automáticamente.

### 5.5 Referencias

Las referencias indican quién recomendó al cliente o por qué medio conoció a Créditos Horizonte. Es **obligatorio registrar al menos una referencia**. Se pueden agregar varias y combinar distintos tipos.

Al abrir el formulario ya aparece una referencia en blanco lista para completarse.

#### Cómo agregar una referencia

1. Presione el botón **Añadir referencia**.
2. En el campo **Tipo**, elija una de las opciones disponibles:
   - **Persona:** alguien que recomendó al cliente o que puede dar información sobre él.
   - **Publicidad:** el cliente conoció a la empresa por un anuncio, volante, radio, etc.
   - **Red social:** el cliente conoció a la empresa por Facebook, Instagram, TikTok u otra red social.
3. Según el tipo elegido, el sistema mostrará los datos que deben completarse (ver tablas siguientes).
4. Para eliminar una referencia, presione el ícono del tacho de basura ubicado a su derecha.

#### Datos cuando el tipo es "Persona"

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Nombre** | Sí | Entre 3 y 100 caracteres. Solo letras y espacios (se permiten tildes y la letra ñ). |
| **Teléfono** | Sí | Exactamente 9 números. |

#### Datos cuando el tipo es "Publicidad" o "Red social"

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Detalle** | Sí | Entre 3 y 100 caracteres. Se permite cualquier texto. |

Ejemplos de detalle: *Facebook*, *Volante en el mercado central*, *Anuncio en Radio Exitosa*.

#### Consideraciones sobre las referencias

- Si no se registra ninguna referencia, el sistema mostrará el mensaje *"Se requiere al menos una referencia."* y no permitirá avanzar.
- Si se cambia el tipo de una referencia ya completada, se borrarán los datos que no correspondan al nuevo tipo.
- Para el nombre y el teléfono de una persona se aplican las mismas reglas que para los datos personales del cliente: sin números ni símbolos en el nombre, y sin espacios, guiones ni prefijo de país en el teléfono.

---

## 6. Etapa 2: Información Laboral

En esta etapa se registran los datos del trabajo del cliente.

### 6.1 Datos generales

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Tipo de contrato** | Sí | Se elige de una lista. |
| **Tipo de trabajo** | Sí | Se elige de una lista: Gerencia Regional de Educación, Educación, Policía Nacional del Perú, MINSA o Gobierno Regional. |

Los demás datos laborales aparecen en pantalla **solo después de elegir el tipo de trabajo**, y dependen del tipo elegido (ver sección 6.2).

### 6.2 Datos según el tipo de trabajo

#### Gerencia Regional de Educación

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Número modular** | Sí | Máximo 50 caracteres. |
| **Código NEXUS** | No | Máximo 50 caracteres. |
| **Tipo de institución** | Sí | Se elige de una lista: *Instituto* o *GRELL*. |

#### Educación

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **UGEL** | Sí | Se elige de una lista: UGEL 1, UGEL 2, UGEL 3 o UGEL 4. |
| **Título** | Sí | Se elige de una lista: *Administrativo* o *Docente*. |
| **Número modular** | Sí | Solo letras y números. Máximo 50 caracteres. |
| **Código NEXUS** | Sí | Solo letras y números. Máximo 50 caracteres. |

#### Policía Nacional del Perú y MINSA

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Código de identificación personal** | Sí | Solo letras y números. Máximo 50 caracteres. |

#### Gobierno Regional

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Número modular** | Sí | Máximo 50 caracteres. |

#### Otros tipos de trabajo

Si el administrador agrega un nuevo tipo de trabajo, se solicitará:

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Detalles** | Sí | Máximo 255 caracteres. |

### 6.3 Datos de la empresa

Este bloque se muestra siempre, sin importar el tipo de trabajo elegido.

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Nombre de la empresa** | Sí | Máximo 255 caracteres. |
| **Dirección de la empresa** | Sí | Máximo 255 caracteres. |
| **Referencia de la dirección** | Sí | Máximo 255 caracteres. |

### 6.4 Consideraciones sobre la información laboral

- Las listas de tipos de institución, UGEL y títulos pueden ser actualizadas por el administrador desde el módulo **Sistema**.
- Si se cambia el tipo de trabajo, los datos ya ingresados para el tipo anterior no se borran: solo dejan de mostrarse. Así se conserva la información registrada anteriormente para el cliente.

---

## 7. Etapa 3: Información Bancaria

En esta etapa se registran las dos tarjetas del cliente: la **tarjeta principal** y la **tarjeta secundaria**. **Ambas son obligatorias.**

La tarjeta secundaria es una extensión de la principal: pertenece al mismo banco y está asociada a la misma cuenta. Por eso, el **banco**, el **tipo de cuenta** y el **número de cuenta** se ingresan una sola vez, en el bloque **Datos Generales**, y se aplican a ambas tarjetas.

### 7.1 Datos Generales

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Banco** | Sí | Se elige de una lista. Se aplica a ambas tarjetas. |
| **Tipo de cuenta** | Sí | Se elige de una lista. Se aplica a ambas tarjetas. |
| **Número de cuenta** | Sí | Máximo 40 caracteres. Se aplica a ambas tarjetas. |

### 7.2 Tarjeta principal

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Número de tarjeta** | Sí | Hasta 16 números. |
| **Fecha de expiración** | Sí | Mes y año, en formato MM / AA. La tarjeta no debe estar vencida. |

El titular de la tarjeta principal es el propio cliente: el sistema toma sus nombres y apellidos de la Etapa 1, por lo que no se solicitan en este bloque.

### 7.3 Tarjeta secundaria

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Nombres** | Sí | Nombre completo del titular de la tarjeta secundaria. Máximo 150 caracteres. |
| **Tipo de documento** | Sí | Documento de identidad del titular. Se elige de una lista. |
| **Número de documento** | Sí | Máximo 20 caracteres. |
| **Número de tarjeta** | Sí | Hasta 16 números. |
| **Fecha de expiración** | Sí | Mes y año, en formato MM / AA. La tarjeta no debe estar vencida. |

En este bloque no se solicitan el banco, el tipo de cuenta ni el número de cuenta, ya que se toman de **Datos Generales**.

### 7.4 Consideraciones sobre la información bancaria

- **Número de tarjeta:** escriba solo los números. El sistema los agrupa automáticamente de cuatro en cuatro (por ejemplo, *1234 5678 9012 3456*) y elimina cualquier carácter que no sea un número.
- **Fecha de expiración:** escriba el mes y los dos últimos números del año, sin separadores; el sistema agrega la barra automáticamente (por ejemplo, *0828* se muestra como *08 / 28*). Si la fecha está incompleta, se mostrará el mensaje *"La fecha debe tener el formato MM / AA."*
- El mes debe estar entre 01 y 12; en caso contrario se mostrará el mensaje *"El mes debe estar entre 01 y 12."*
- Se acepta una tarjeta que vence en el mes actual, pero no una que venció en un mes anterior. El mes actual se toma según la fecha en Perú (hora de Lima). Si la tarjeta está vencida, se mostrará el mensaje *"La tarjeta está vencida."* y no se podrá avanzar.
- Al modificar un cliente cuya tarjeta ya venció, será necesario actualizar la fecha de expiración (o la tarjeta) antes de guardar cualquier cambio.
- El titular de la tarjeta secundaria puede ser una persona distinta del cliente. En su número de documento no se revisa la cantidad exacta de números según el tipo de documento, solo que no supere los 20 caracteres.

---

## 8. Etapa 4: Información Legal

### 8.1 Carta notarial

Este bloque es **opcional**: puede dejarse vacío si el cliente no cuenta con una carta notarial.

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Tipo de carta** | No | Se elige de una lista: *Poder fuera de registro* o *RR. PP.* |
| **Fecha de registro** | Solo para *Poder fuera de registro* | Debe ser la fecha de hoy o una fecha anterior. |
| **Fecha de ingreso** | Solo para *RR. PP.* | Debe ser la fecha de hoy o una fecha anterior. |
| **Fecha de expiración** | Solo para *Poder fuera de registro* | Debe ser una fecha posterior a hoy. |

#### Consideraciones sobre la carta notarial

- Las fechas aparecen en pantalla una vez elegido el tipo de carta. Para **Poder fuera de registro** se solicitan la fecha de registro y la fecha de expiración; para **RR. PP.** solo la fecha de ingreso.
- Si se cambia el tipo de carta a **RR. PP.**, la fecha de expiración se borrará automáticamente. La fecha ya ingresada se conserva como fecha de ingreso.
- Para quitar la carta notarial, presione el botón con el símbolo **X** ubicado al lado del tipo de carta.
- Las fechas se evalúan tomando como referencia la fecha actual en Perú (hora de Lima).
- **Fecha de registro / Fecha de ingreso:**
  - No puede ser una fecha futura.
  - No puede ser anterior a la fecha de nacimiento del cliente.
- **Fecha de expiración:**
  - Debe ser, como mínimo, el día de mañana. No se aceptan cartas que vencen hoy ni cartas ya vencidas.
  - Debe ser posterior a la fecha de registro.

### 8.2 Carta poder

Este bloque es **opcional**: puede dejarse vacío si el cliente no cuenta con una carta poder.

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Número de registro** | No | Máximo 100 caracteres. |
| **Carta poder revocada** | No | Casilla que se marca si la carta poder fue revocada. Solo se habilita cuando se ingresa el número de registro. |

#### Consideraciones sobre la carta poder

- La carta poder corresponde siempre al mismo banco de la tarjeta principal (ver sección 7.1), por lo que no se solicita el banco en este bloque.
- Si se deja vacío el número de registro, se considera que el cliente no tiene carta poder.
- Si se borra el número de registro, la casilla de carta poder revocada se desmarca automáticamente.
- Al editar un cliente, se puede marcar o desmarcar la casilla de carta poder revocada en cualquier momento.

---

## 9. Etapa 5: Comentarios

En esta etapa se pueden registrar observaciones adicionales sobre el cliente, por ejemplo acuerdos especiales, horarios en los que se le puede contactar o cualquier dato que no tenga un campo propio en el formulario.

Este bloque es **opcional**: el formulario se abre sin comentarios y puede enviarse sin agregar ninguno.

| Dato | ¿Obligatorio? | Condiciones |
|---|---|---|
| **Comentario** | No | Máximo 500 caracteres por comentario. |

### Cómo agregar un comentario

1. Presione el botón **Añadir comentario**. Aparecerá un recuadro con el título *Comentario #1* (o el número que corresponda).
2. Escriba el comentario en el recuadro.
3. Repita los pasos anteriores para agregar más comentarios. No hay un límite en la cantidad de comentarios.
4. Para eliminar un comentario, presione el ícono del tacho de basura ubicado a su derecha.

### Consideraciones sobre los comentarios

- No deje comentarios en blanco: si agrega un comentario vacío, el sistema mostrará el mensaje *"El comentario no puede estar vacío."* y no permitirá registrar al cliente. Escríbalo o elimínelo antes de presionar **Enviar**.
- Si un comentario supera los 500 caracteres, el sistema mostrará el mensaje *"El comentario no puede exceder los 500 caracteres."*
- Los comentarios se numeran según el orden en que aparecen en pantalla. Al eliminar uno, los siguientes se vuelven a numerar.
- Al modificar un cliente, se muestran los comentarios que ya tenía registrados. Al guardar, los comentarios quedan exactamente como se ven en pantalla: los que se hayan eliminado del formulario se borran definitivamente.

---

## 10. Consideraciones generales

- Las mismas condiciones descritas en este manual se aplican cuando se **modifican** los datos de un cliente ya registrado. Si un cliente registrado anteriormente tiene algún dato que no cumple estas condiciones, será necesario corregirlo antes de poder guardar cualquier cambio en su ficha.
