# DECKSMITHS

![Nuevo Logo](images/logoActualizado.png)

## MIEMBROS DEL GRUPO:

    1. ÁLVARO AVILÉS VALENZUELA

    2. ÁNGEL RAMÍREZ VEGA

    3. JAVIER CASTILLO IGLESIAS

    4. ROBERTO FRITSCHI LUACES


## Referencias y Bibliografía Consultada

- **Apuntes y material docente de la asignatura:**
  - Departamento de Lenguajes y Sistemas Informáticos, Universidad de Sevilla. *Apuntes y material docente de la asignatura Introducción a la Ingeniería del Software y los Sistemas de Información I (IISSI-1)*, Grado en Ingeniería Informática – Ingeniería del Software

- **Documentación técnica de sistemas gestores de bases de datos:**
  - MariaDB Foundation. *MariaDB Knowledge Base: Basic SQL Statements, Data Types, Foreign Keys, Triggers, Stored Procedures and Functions*. Disponible en: https://mariadb.com/kb/en/library/

- **Fuentes de dominio de *Magic: The Gathering*:**
  - Wizards of the Coast. *Magic: The Gathering Comprehensive Rules* (reglas de construcción de mazos, formatos *Standard* y *Commander*, límite de copias, tierras básicas e identidad de color). Disponible en: https://magic.wizards.com/en/rules
  - Scryfall LLC. *Scryfall API & Card Database* (consulta de atributos oficiales de cartas, textos de reglas, costes de maná, expansiones e ilustraciones). Disponible en: https://scryfall.com/docs/api




## 1. Introducción al problema:
   
Magic: The Gathering es uno de los juegos de cartas coleccionables más complejos del mundo, con una trayectoria de décadas y decenas de miles de cartas editadas. Para la comunidad de jugadores, el deckbuilding (o construcción de mazos) representa el núcleo estratégico del juego: una tarea exigente que requiere comprender a fondo las dinámicas, sinergias y complementos entre cartas.

Sin embargo, la realidad práctica de la mayoría de los aficionados dista mucho de ser ideal. Tras años acumulando cartas físicas o digitales, el inventario personal acaba disperso en carpetas, cajas y fundas. Digitalizar este catálogo suele convertirse en una labor tediosa, pesada y que habitualmente se pospone de forma indefinida.

Esta falta de control centralizado deriva en un problema complejo de análisis combinatorio: determinar qué mazos competitivos o viables se pueden construir exclusivamente con las cartas que ya se poseen resulta inalcanzable de forma manual. Como consecuencia, ocurre un doble impacto negativo:

Gasto innecesario: Los jugadores recurren al mercado secundario para adquirir cartas que consideran indispensables, ignorando que ya conservan alternativas funcionales en sus archivadores.

Rendimiento subóptimo: Se termina compitiendo con mazos incompletos por no haber identificado las combinaciones tácticas que permanecían ocultas en la propia colección.

Para responder a esta problemática, se propone una plataforma concebida para simplificar el registro del inventario y eliminar la fricción en el seguimiento del material disponible. El valor diferencial del sistema radica en su motor de generación automática de mazos: a diferencia de las herramientas convencionales —que diseñan listas ideales bajo el supuesto de que el jugador dispone de todo el catálogo existente—, este motor establece la colección real del usuario como el límite estricto de búsqueda.

A partir de este inventario, el sistema evalúa las cartas utilizables, calcula la base de tierras adecuada y genera listas totalmente legales y optimizadas para formatos como Standard o Commander, permitiendo al jugador maximizar su inversión y sacar el máximo partido a sus cartas sobre la mesa.
        
## 2. Glosario de términos
        
Carta: Unidad básica del juego. Posee atributos como coste de maná, color, tipo (criatura, instantáneo, conjuro, tierra) y opcionalmente un efecto y una descripción.
    
![Carta](images/fotoCarta.png)


Colección: Es el conjunto de cartas de Magic que posee un usuario registrado en el sistema.

Color (Maná): Es el sistema de recursos o "habilidades por categorías" del juego, se define la categoría por colores (Blanco, Azul, Negro, Rojo, Verde e Incoloro). Define la identidad de las cartas y los mazos.

Curva de maná: Distribución gráfica o numérica de las cartas de un mazo según su coste de maná.

Formato: Es el conjunto de reglas que define qué cartas se permite jugar y qué reglaje debe seguir el usuario a la hora de construir su mazo (ya sea Standard o Commander).

Formato Standard: Los mazos deben contener al menos 60 cartas. Se permiten hasta 4 copias de la misma carta de un listado de cartas permitidas a excepción de tierras básicas que carecen de limitante. Solo pueden utilizarse cartas de las últimas colecciones añadidas a Magic.

Formato Commander: Los mazos deben contener exactamente 100 cartas. Se permite una única copia de cada carta a excepción de las tierras básicas, debe incluir obligatoriamente una Criatura Legendaria llamada comandante y todas las cartas deben usar maná de los colores asociados a los del comandante.

Sets: Paquete temático de cartas que se lanza al mercado de forma periódica (varias veces al año). Cada set introduce un conjunto de nuevas cartas.

Mazo (Deck): Es el conjunto de cartas seleccionado por un jugador para disputar una partida. Debe cumplir las restricciones del formato elegido.



![Mazo](images/fotoMazo.png)



Criatura: Son los monstruos, soldados o bestias que invocas para luchar por ti, estas cartas cuentan con un coste de maná (de uno o más colores), un valor asociado a su fuerza y otro a su resistencia, y un efecto y descripción opcionalmente.

Conjuro: Es un hechizo puntual o una habilidad de una carta de gran poder, que puede ser utilizado tras cumplir una serie de requisitos y consumir la cantidad de maná especificada (ejemplo: lanzar un rayo).

Tierra: Permite generar maná de los colores especificados por la carta.

Tierra básica: Asociada a un único color, permite generar maná de dicho color; a diferencia del resto de cartas, no existe restricción de copias para las tierras básicas, pudiendo llevar todas las que el usuario quiera.

Cementerio: Es el lugar donde se envía un conjuro tras ser usado o las criaturas eliminadas en combate al jugar una partida.

Legalidad: Indicador que determina si un formato se encuentra activo y vigente en el sistema para validar la construcción de mazos, complementado por su lista de cartas prohibidas (*baneadas*) y las expansiones admitidas.

## 3. Visión general del sistema
        
#### Requisitos generales:

- Gestión Privada de Usuarios y Seguridad de Sesiones

El sistema debe permitir que los usuarios se registren, inicien sesión y accedan de forma segura. Cada jugador debe poder manejar su información, su colección personal y sus mazos. Todo debe estar protegido y no accesible para otros usuarios. Esto se logra con el control de sesiones en el servidor.

- Digitalización y Administración del Inventario Personal

El sistema debe ofrecer herramientas para que los usuarios gestionen completamente su colección de cartas. Estas herramientas incluyen alta, edición y eliminación de elementos. También debe permitir la importación masiva de datos. Además, debe tener un sistema de búsqueda con filtros avanzados para revisar el stock real.

- Motor Automático de Generación, Ajuste y Análisis de Mazos

El sistema debe crear mazos de forma automática según el formato de juego y la sinergia que el jugador desee. Debe calcular el número necesario de tierras y permitir que el usuario revise, cambie, exporte y analice gráficamente las listas generadas.

- Control de Reglas, Administración del Catálogo y Sincronización Externa

El servidor debe asegurar que se cumplan las reglas del juego, como los límites de copias, el tamaño de los mazos, las restricciones de color y la disponibilidad real en el inventario. También debe dar a los administradores herramientas para gestionar el catálogo global, actualizar los formatos y mantener la base de datos sincronizada con servicios externos.


Usuarios del sistema:

  - Jugador: Usuario registrado que sube su colección, consulta cartas y genera mazos.

  - Administrador: Usuario encargado de actualizar la base de datos maestra con las nuevas expansiones de cartas de Magic y de gestionar a los usuarios.

## 4. Catálogo de requisitos
        
  ### Requisitos de información (RI):

  RI-01 Carta: Identificador, nombre (oficial y en inglés), coste de maná, colores, tipo, texto de reglas, expansión, imagen y precio.

  RI-02 Colección (Inventario): Cantidad disponible de cada carta (RI-01) asociada a un Usuario (RI-04).

  RI-03 Mazo: Identificador, nombre, formato (RI-05), usuario propietario (RI-04), fecha de creación, estado (incompleto o completo) y lista de cartas incluidas con su cantidad.

  RI-04 Usuario: Identificador, nombre de usuario, correo electrónico, contraseña cifrada, fecha de registro.

  RI-05 Formato (de juego): Identificador, nombre, tamaño de mazo requerido, estado de legalidad y lista de cartas prohibidas.

  RI-06 Sets de expansión: Identificador, nombre, lista de cartas, fecha de lanzamiento.

  RI-07 Carta de Monstruo: Fuerza y resistencia.

  RI-08 Carta de Tierra: Comprobar si es básica y, de serlo, cumplir la restricción de tener un solo color.

  ### Reglas de negocio (RN):

  RN-01 Tamaño mínimo y requerido de mazo: Todo mazo generado o validado dentro del sistema debe cumplir con el tamaño exigido por su formato asociado (`tamanoMazo`): un mínimo de 60 cartas en formatos tradicionales como *Standard* y exactamente 100 cartas en *Commander*. Esta regla actúa como un filtro de seguridad: el sistema no considerará válido ni permitirá guardar un mazo en estado `"COMPLETO"` si no alcanza el número de cartas exigido por su formato.

  RN-02 Límite de copias: Un mazo no puede incluir más de cuatro copias de una misma carta en total en formatos tradicionales (como *Standard*), ni más de una única copia en formato *Commander*. La carta se identifica estrictamente por su identificador y nombre oficial. La única excepción a esta regla son las cartas del tipo “Tierra” cuyo atributo `esBasica` sea verdadero (*Basic Land*, como Llanura, Isla, Pantano, Montaña o Bosque), que se pueden incluir en cantidad ilimitada dentro del mazo siempre que el inventario del usuario lo permita.

  RN-03 Restricción de inventario: El generador y validador de mazos funciona dentro de un espacio limitado por la Colección Personal del usuario. No se pueden incluir cartas que el usuario no tenga, ni se permiten más copias de las que estén registradas en su inventario (`CantidadDisponible`). El sistema revisa en tiempo real cuántas copias de cada carta tiene el usuario antes de agregarla o actualizarla en el mazo, asegurando que todos los mazos se creen con base en lo que realmente posee.
       
  RN-04 Límite de colores por carta: Una carta puede tener entre 0 (incolora) y un máximo de 5 colores asociados. Una carta con 0 colores asociados se clasifica como Incolora (*Colorless*, como la mayoría de los artefactos y tierras), mientras que una carta con 5 colores asociados se clasifica como Pentacolor (posee los colores Blanco, Azul, Negro, Rojo y Verde).

  RN-05 Restricción de color para Tierras Básicas: Si una carta es del tipo Tierra y su atributo `esBasica` es verdadero, entonces debe tener asociado exactamente 1 único color.

 ### Pruebas de aceptación de reglas de negocio
 - Prueba para RN-01 (Tamaño mínimo y requerido de mazo):

Condición inicial: El usuario selecciona o intenta guardar un mazo para el formato Standard que contiene un total de 55 cartas.

Acción: El sistema ejecuta el proceso de validación para cambiar el estado del mazo a `"COMPLETO"` o guardar el resultado.

Resultado esperado: El sistema no permite guardar el mazo en estado `"COMPLETO"`, notifica al usuario que no alcanza el tamaño mínimo de 60 cartas y lo mantiene en estado `"INCOMPLETO"` hasta completar la cantidad requerida.         

- Prueba para RN-02 (Límite de copias):

  Condición inicial: El usuario tiene 6 copias de la carta "Relámpago" en su colección.

  Acción: El sistema intenta generar un mazo rojo de formato Standard e incluir las 6 copias.

  Resultado esperado: El sistema incluye solo 4 copias de "Relámpago" en el mazo y busca otras alternativas para rellenar el resto del mazo.

- Prueba para RN-03 (Restricción de inventario):

  Condición inicial: El usuario tiene 0 copias de "Tarmogoyf".

  Acción: Se solicita la generación de un mazo verde de formato Modern.

  Resultado esperado: El mazo generado no incluye "Tarmogoyf" en su lista bajo ninguna circunstancia, utilizando solo las cartas disponibles en el inventario del usuario.

- Prueba para RN-04 (Límite de colores por carta):

  Condición inicial: El sistema procesa una carta de la colección que intenta registrar un sexto color adicional cuando ya cuenta con los 5 colores asignados.

  Acción: El sistema valida la información de color asociada a la carta antes de permitir su inserción.

  Resultado esperado: El sistema marca la operación como no válida por exceder el máximo de 5 colores permitidos y rechaza la inserción.

- Prueba para RN-05 (Restricción de color para Tierras Básicas):

  Condición inicial: Existe en el sistema una carta con el tipo "Tierra" y el atributo `esBasica` en verdadero, pero tiene registrados 2 colores (o 0 colores).

  Acción: El sistema valida la carta durante la asignación de colores o inclusión como tierra básica al mazo.

  Resultado esperado: El sistema detecta la inconsistencia, rechaza la operación y exige que la carta tenga asociado exactamente 1 único color.




### Requisitos funcionales (Solo listados y consultas)

RF-01: **Consultar ficha completa de una carta**
         
Como usuario del sistema, 
quiero abrir la ficha completa de cualquier carta de la base de datos central, visualizando sus datos oficiales:
nombre en español e inglés, coste de maná, tipo, efecto, descripción, ilustración, set y formatos legales,
para conocer con precisión las características y reglas oficiales de la carta.
  
RF-02: **Listar y filtrar la colección personal del usuario**
          
Como coleccionista,
quiero consultar un listado paginado con las cartas de mi inventario personal, filtrable por color, tipo, rareza
o coste, y con el recuento exacto de copias,
para gestionar y conocer el estado real de mi inventario digital o físico.
            
RF-03: **Listar mazos generados**
         
Como usuario interesado en la creación de mazos, 
quiero visualizar un listado general con todos los mazos que he creado o guardado en el sistema, indicando su nombre,
formato y fecha de última modificación,
para acceder rápidamente a cualquier mazo previamente guardado.

RF-04: **Consultar composición detallada de un mazo**
  
Como usuario interesado en la creación de mazos,
quiero seleccionar un mazo específico para poder revisar las cartas que contiene organizadas por tipo de carta 
(criaturas, hechizos, tierras) y zonas (mazo principal o comandante), junto con el número de copias de cada carta,
para analizar la estructura interna y composición del mazo seleccionado.

RF-05: **Buscar cartas en la base de datos maestra**
          
Como usuario del sistema,
quiero realizar búsquedas avanzadas en el catálogo global aplicando filtros combinados por nombre, 
texto de reglas, coste de maná convertido, formato y set,
para localizar rápidamente cartas específicas dentro de la base de datos general de Magic.
    
RF-06: **Sugerir mazos viables según la colección (Motor de Sugerencias)**
         
Como jugador que busca nuevas opciones de juego,
quiero que el sistema analice mi inventario personal y lo compare con listas de mazos ya creados, 
mostrándome sugerencias ordenadas por el porcentaje de cartas que ya poseo,
para identificar qué mazos funcionales puedo armar inmediatamente o con adquisiciones mínimas.
         
RF-07: **Consultar cartas faltantes y coste de adquisición**
         
Como jugador interesado en completar un mazo,
quiero generar una lista exacta de las cartas y cantidades que me faltan para terminar un mazo incompleto, 
junto con una estimación económica basada en precios actuales de mercado,
para planificar mis compras de forma eficiente.
         
RF-08: **Consultar métricas y análisis estadístico del mazo**
         
Como usuario interesado en la creación de mazos,
quiero visualizar gráficos de análisis de un mazo, como la curva de maná, proporciones de colores frente a 
fuentes de maná y coste medio de las cartas del mazo,
para comprobar si la baraja está equilibrada y es competitiva.

RF-09: **Garantizar la privacidad de los mazos de usuario**
        
Como propietario de un mazo,
quiero que mis listas de mazos creados sean estrictamente privadas y bloqueadas frente a otros usuarios
o visitantes no autorizados,
para proteger mis estrategias de juego y creaciones personales frente a terceros.

RF-10: **Consultar historial de modificaciones y versiones del mazo**
       
Como usuario interesado en la creación de mazos,
quiero que el sistema guarde un registro automático de cada cambio en mis barajas, permitiéndome consultar
una línea temporal y comparar dos versiones con las adiciones o bajas resaltadas,
para evaluar la evolución histórica de mis listas y deshacer cambios si es necesario.

## 5. Escenarios de prueba

**EP-01:**

Objetivo: Comprobar que un usuario no puede añadir una carta ilegal o prohibida en un formato ni exceder el número máximo permitido al añadir cartas a su propio mazo en el sistema de gestión.

Descripción textual: Un cliente llamado Iker Rodriguez intenta añadir la carta "Black Lotus" (carta ultra rara prohibida en el formato Commander) a su mazo. El sistema detecta que la carta figura en la lista de cartas baneadas para dicho formato, valida que no es posible añadirla y devuelve un mensaje de error indicando: `'Carta no válida para añadir al mazo, seleccione otra carta válida'`.

Objetos involucrados:
u1:Usuario(id=1,nombre='Iker Rodriguez',correoelectronico='ikerrodr6967@gmail.com',contraseñacifrada='ajduy27y3evgy7ujhbgvfrty',fecharegistro=21/10/2025)
c1:Carta(identificador='bklot',nombre='Black Lotus',costemana=0,tipo='artefacto',textoReglas='Carta muy poderosa',imagen='blj2ue928u.url',precio=7500000)
m1:Mazo(id=223323,nombre='Mimazo1',fechacreacion=15/06/2026,estado='INCOMPLETO')
f1:Formato(id=221,nombre='Commander',tamañoMazo=100,legalidad=TRUE)

![Diagrama ep1](images/diagramaep1.png)

**EP-02:**

Objetivo: Comprobar que el sistema no permite guardar un mazo en estado `"COMPLETO"` si no se alcanza el tamaño mínimo de 60 cartas requerido para formatos tradicionales como Standard.

Descripción textual: El usuario intenta guardar un mazo para el formato Standard que contiene un total de 55 cartas. El sistema ejecuta el proceso de validación, detecta que no se cumple el tamaño mínimo exigido por el formato (60 cartas), impide guardar el mazo como `"COMPLETO"`, notifica al usuario del error y lo mantiene en estado `"INCOMPLETO"`.

Objetos involucrados:
u1:Usuario(id=2,nombre='Pablo',correoelectronico='pablo@gmail.com',contraseñacifrada='y7ujhbgvfrty',fecharegistro=21/12/2025)
m1:Mazo(id=553323,nombre='MimazoStandard',fechacreacion=15/07/2026,estado='INCOMPLETO',totalcartas=55)
f1:Formato(id=101,nombre='Standard',tamañoMazo=60,legalidad=TRUE)

![Diagrama ep2](images/diagramaep2.png)

**EP-03:**

Objetivo: Comprobar que el generador de mazos respeta estrictamente la restricción de inventario, impidiendo añadir cartas que el usuario no posee.

Descripción textual: El usuario posee 0 copias de la carta "Tarmogoyf" en su inventario. Al solicitar la generación de un mazo verde de formato Modern, el sistema revisa en tiempo real las existencias y el mazo generado no incluye "Tarmogoyf" bajo ninguna circunstancia, utilizando solo las cartas disponibles en la colección personal.   

Objetos involucrados:
u1:Usuario(id=3,nombre='Pepe',correoelectronico='pepe@gmail.com',contraseñacifrada='hbgvfrty',fecharegistro=21/10/2025)
c1:Carta(identificador='trm01',nombre='Tarmogoyf',costemana=2,tipo='criatura',textoReglas='Poder y resistencia basados en tipos de carta',imagen='tarmogoyf.url',precio=30)
col1:Coleccion(cantidadDisponible=0)
m1:Mazo(id=223325,nombre='MazoVerde',fechacreacion=15/06/2026,estado='INCOMPLETO')

## 6. Modelado Conceptual y Relacional (3FN)

### Modelo antes de la transformación a 3FN

![Modelo uml](images/Modelo.png)


### Modelo después de la transformación a 3FN

![Modelo UML 3FN](images/modelouml3FN.png)

### **Matriz de Trazabilidad del Proyecto**

| Requisito / Regla | Usuario | Carta | CartaMonstruo | CartaTierra | Coleccion | Mazo | Formato | SetExpansion | poseeColeccion | perteneceASet | creaMazo | seRigePorFormato | incluyeCartaMazo | esUn (Herencia) | RestriccionTierraBasica | RestriccionFormato | RestriccionPrivacidad |
|:------------------|:-------:|:-----:|:-------------:|:-----------:|:---------:|:----:|:-------:|:------------:|:--------------:|:-------------:|:--------:|:----------------:|:----------------:|:---------------:|:-----------------------:|:------------------:|:---------------------:|
| **RI-01 Carta** | | **X** | | | | | | | | | | | | | | | |
| **RI-02 Colección** | **X** | **X** | | | **X** | | | | **X** | | | | | | | | |
| **RI-03 Mazo** | **X** | **X** | | | | **X** | **X** | | | | **X** | **X** | **X** | | | | |
| **RI-04 Usuario** | **X** | | | | | | | | | | | | | | | | |
| **RI-05 Formato** | | | | | | **X** | **X** | | | | | **X** | | | | **X** | |
| **RI-06 Sets de expansión** | | **X** | | | | | | **X** | | **X** | | | | | | | |
| **RI-07 Carta de Monstruo** | | **X** | **X** | | | | | | | | | | | **X** | | | |
| **RI-08 Carta de Tierra** | | **X** | | **X** | | | | | | | | | | **X** | **X** | | |
| **RN-01 Tamaño mínimo y requerido de mazo** | | | | | | **X** | **X** | | | | | **X** | **X** | | | **X** | |
| **RN-02 Límite de copias** | | **X** | | **X** | | **X** | **X** | | | | | **X** | **X** | | | **X** | |
| **RN-03 Restricción de inventario** | **X** | **X** | | | **X** | **X** | | | **X** | | | | **X** | | | | **X** |
| **RN-04 Límite colores por carta** | | **X** | | | | | | | | | | | | | | | |
| **RN-05 Color tierras básicas** | | **X** | | **X** | | | | | | | | | | **X** | **X** | | |



## 7. Justificación de la Estrategia de Transformación

En el **Modelo Conceptual (MC)** de nuestra aplicación de gestión de mazos de *Magic*, tenemos una jerarquía de generalización mediante la superclase **Carta** y las clases hijas **Tierra** y **Monstruo**.

Es **incompleta**, pues existen otros tipos de cartas como conjuros que no se pueden clasificar en ninguna de estas clases, y es **disjunta**, ya que no pueden ser ambos tipos a la vez. Para traducir esto al **Modelo Relacional (MR)** hemos decidido crear una tabla para la clase padre y otras tablas independientes para cada hija, quedando el esquema de esta forma:

- **Cartas** (`id`, `nombre`, `costeMana`, `tipo`, `textoReglas`, `imagen`, `precio`, `expansionId`) — **PK:** `id`
- **Tierras** (`cartaId`, `esBasica`) — **PK y FK:** `cartaId` $\rightarrow$ `Cartas(id)`
- **Monstruos** (`cartaId`, `fuerza`, `resistencia`) — **PK y FK:** `cartaId` $\rightarrow$ `Cartas(id)`

Hemos elegido esta opción frente a otras posibles por varios motivos:

- **Encaja con la especialización incompleta:** Al tener una tabla propia para `Cartas`, podemos registrar en ella directamente el resto de cartas del juego (instantáneos, encantamientos, artefactos, etc.) sin forzarlas a pertenecer a ninguna subclase. Si hubiéramos creado tablas solo para las subclases, no tendríamos dónde guardar esas cartas sin repetir su clasificación.
- **Evitamos columnas llenas de valores nulos (`NULL`):** Si hubiésemos juntado toda la jerarquía en una sola tabla `Cartas`, cada carta que no fuera monstruo tendría los campos `fuerza` y `resistencia` nulos, y cada carta que no fuese del tipo tierra tendría `esBasica` a nulo. Separarlas mantiene las tablas aisladas y evita tener que controlar qué campos son nulos mediante restricciones.
- **Simplificamos las claves foráneas del resto del sistema:** Al conservar `Cartas` como entidad central, el resto de tablas del modelo (`CantidadCartasEnMazos`, `Colecciones`, `CartasBaneadasFormato`, `CartaColores` y `Expansiones`) pueden relacionarse directamente a una única clave primaria (`Cartas.id`), en lugar de tener que gestionar las conexiones o referencias divididas entre varias tablas.
- **Mantenemos el diseño en Tercera Forma Normal (3FN):** Cada tabla almacena de forma única los datos propios de su entidad, eliminando repeticiones y dependencias innecesarias.

### Justificación de la Normalización (De 1FN a 3FN)

Al pasar el modelo conceptual a tablas, el objetivo no era solo cumplir con la teoría, sino asegurarnos de que la base de datos no tuviera datos repetidos ni fallos al guardar o borrar información. Este es el camino que hemos seguido paso a paso:

1. Primera Forma Normal (1FN): Un dato por celda
- **Qué hemos cambiado:** En lugar de guardar todos los colores de una carta o de un mazo juntos en una misma celda (como `"Rojo, Azul"`) o abrir cinco columnas fijas (`color1`, `color2`...), hemos sacado los colores a dos tablas aparte: **`CartaColores`** y **`MazoColores`**.
- **Por qué lo hicimos:** Si los colores fueran texto suelto en una celda, buscar cartas rojas obligaría a hacer búsquedas lentas y sería imposible usar un `ENUM` o contar colores en nuestros triggers (para controlar el máximo de 5 colores de **RN-04** o el color único de las tierras básicas de **RN-05**). Tampoco tenía sentido crear cinco columnas porque la mayoría de cartas son incoloras o de un solo color, lo que dejaría casi toda la tabla llena de valores `NULL`.

2. Segunda Forma Normal (2FN): No mezclar datos de tablas distintas
- **Qué hemos cambiado:** En las tablas intermedias que unen entidades —**`CantidadCartasEnMazos`** y **`Colecciones`**— hemos dejado únicamente las cantidades (`cantidad` y `CantidadDisponible`), manteniendo los nombres, precios y estados en sus tablas originales (**`Cartas`** y **`Mazos`**).
- **Por qué lo hicimos:** Si metiéramos el nombre del mazo o el precio de una carta dentro de `CantidadCartasEnMazos`, el nombre del mazo se repetiría 60 veces seguidas (una por cada carta) y el precio de una misma carta se duplicaría cientos de veces en todos los mazos donde apareciera. Además, si un usuario vaciara su mazo o vendiera su última carta de la colección, borraríamos sin querer los datos propios de esa carta o de ese mazo.

3. Tercera Forma Normal (3FN): Cada dato en su entidad
- **Qué hemos cambiado:** Hemos sacado **`Formatos`** y **`Expansiones`** como tablas independientes en lugar de meter el tamaño del mazo dentro de `Mazos` o la fecha de salida de la edición dentro de `Cartas`. También hemos separado la jerarquía de cartas en **`Cartas`**, **`Tierras`** y **`Monstruos`**.
- **Por qué lo hicimos:** El tamaño mínimo del mazo (60 o 100 cartas) depende del formato, no de cada mazo individual. Si guardásemos ese tamaño dentro de `Mazos`, alguien podría crear un mazo *Standard* de 40 cartas y romper la regla **RN-01**. Al separar `Formatos` y `Expansiones`, podemos dar de alta nuevas ediciones o reglas en el sistema sin necesidad de tener cartas o mazos creados previamente, y evitamos llenar `Cartas` de campos nulos (`fuerza`, `resistencia` o `esBasica`) cuando registramos hechizos o artefactos.



### Clasificación de Claves y Esquema Final en 3FN

Para conectar todas estas tablas sin perder la coherencia de los datos, cada relación queda definida mediante sus claves:

- **Clave Primaria (`PK`):** Es el identificador único de cada fila. No se puede repetir ni dejar vacío (`NULL`).
- **Clave Alternativa (`AK`):** Atributo o conjunto de atributos que también identifica de forma única cada fila (`UNIQUE`).
- **Clave Foránea (`FK`):** Es el campo que conecta una tabla con la clave primaria de otra. Garantiza que no existan datos huérfanos (por ejemplo, impide asignar `usuarioId = 99` a un mazo si ese usuario no existe previamente en `Usuarios`).

Así queda finalmente nuestro esquema relacional normalizado:

- **Usuarios** (`id`, `nombreUsuario`, `correoElectronico`, `contrasenaCifrada`, `fechaRegistro`) — **PK:** `id` | **AK:** `correoElectronico`
- **Formatos** (`id`, `nombre`, `tamanoMazo`, `legalidad`) — **PK:** `id`
- **Expansiones** (`id`, `nombre`, `fechaLanzamiento`) — **PK:** `id`
- **Cartas** (`id`, `nombre`, `costeMana`, `tipo`, `textoReglas`, `imagen`, `precio`, `expansionId`) — **PK:** `id` | **FK:** `expansionId` $\rightarrow$ `Expansiones(id)`
- **Tierras** (`cartaId`, `esBasica`) — **PK y FK:** `cartaId` $\rightarrow$ `Cartas(id)`
- **Monstruos** (`cartaId`, `fuerza`, `resistencia`) — **PK y FK:** `cartaId` $\rightarrow$ `Cartas(id)`
- **Mazos** (`id`, `nombre`, `fechaCreacion`, `usuarioId`, `formatoId`, `estado`) — **PK:** `id` | **FKs:** `usuarioId` $\rightarrow$ `Usuarios(id)`, `formatoId` $\rightarrow$ `Formatos(id)`
- **CantidadCartasEnMazos** (`id`, `mazoId`, `cartaId`, `cantidad`) — **PK:** `id` | **AK:** `{mazoId, cartaId}` | **FKs:** `mazoId` $\rightarrow$ `Mazos(id)`, `cartaId` $\rightarrow$ `Cartas(id)`
- **Colecciones** (`usuarioId`, `cartaId`, `CantidadDisponible`) — **PK:** `{usuarioId, cartaId}` | **FKs:** `usuarioId` $\rightarrow$ `Usuarios(id)`, `cartaId` $\rightarrow$ `Cartas(id)`
- **MazoColores** (`mazoId`, `tipoColor`) — **PK:** `{mazoId, tipoColor}` | **FK:** `mazoId` $\rightarrow$ `Mazos(id)`
- **CartaColores** (`cartaId`, `tipoColor`) — **PK:** `{cartaId, tipoColor}` | **FK:** `cartaId` $\rightarrow$ `Cartas(id)`
- **CartasBaneadasFormato** (`formatoId`, `cartaId`) — **PK:** `{formatoId, cartaId}` | **FKs:** `formatoId` $\rightarrow$ `Formatos(id)`, `cartaId` $\rightarrow$ `Cartas(id)`

## 8. Matriz de Trazabilidad MC / MR / SQL

Esta matriz conecta cada elemento del diagrama conceptual con su esquema relacional y su sentencia SQL definitiva:

| Elemento en el MC | Transformación en el MR | Implementación en Código SQL | Regla aplicada |
| :--- | :--- | :--- | :--- |
| **Usuario** *(Entidad)* | `Usuarios(id, nombreUsuario, correoElectronico, contrasenaCifrada, fechaRegistro)`<br>**PK:** `id`<br>**AK:** `correoElectronico` | `CREATE TABLE Usuarios (id INT PRIMARY KEY AUTO_INCREMENT, nombreUsuario VARCHAR(255) NOT NULL, correoElectronico VARCHAR(255) NOT NULL UNIQUE, ...)` | Entidad $\rightarrow$ Relación en plural + clave primaria `id` autoincremental + AK en correo. |
| **Formato** *(Entidad)* | `Formatos(id, nombre, tamanoMazo, legalidad)`<br>**PK:** `id` | `CREATE TABLE Formatos (id INT PRIMARY KEY AUTO_INCREMENT, nombre VARCHAR(255) NOT NULL, tamanoMazo INT NOT NULL, legalidad BOOLEAN NOT NULL)` | Entidad $\rightarrow$ Relación en plural + `id`. |
| **Expansión** *(Entidad)* | `Expansiones(id, nombre, fechaLanzamiento)`<br>**PK:** `id` | `CREATE TABLE Expansiones (id INT PRIMARY KEY AUTO_INCREMENT, nombre VARCHAR(255) NOT NULL, fechaLanzamiento DATE NOT NULL)` | Entidad $\rightarrow$ Relación en plural + `id`. |
| **Mazo** *(Entidad)* | `Mazos(id, nombre, fechaCreacion, usuarioId, formatoId, estado)`<br>**PK:** `id` | `CREATE TABLE Mazos (id INT PRIMARY KEY AUTO_INCREMENT, ..., estado ENUM('INCOMPLETO', 'COMPLETO') DEFAULT 'INCOMPLETO' NOT NULL)` | Entidad $\rightarrow$ Relación en plural + `id` + atributo de estado para validar RN-01. |
| **crea** *(Usuario 1 - \* Mazo)* | **FK:** `usuarioId` $\rightarrow$ `Usuarios(id)` en `Mazos` | `usuarioId INT NOT NULL, FOREIGN KEY (usuarioId) REFERENCES Usuarios(id) ON DELETE RESTRICT ON UPDATE CASCADE` | Asociación 1:N $\rightarrow$ FK en el lado N (`Mazos`). |
| **se juega en** *(Formato 1 - \* Mazo)* | **FK:** `formatoId` $\rightarrow$ `Formatos(id)` en `Mazos` | `formatoId INT NOT NULL, FOREIGN KEY (formatoId) REFERENCES Formatos(id) ON DELETE RESTRICT ON UPDATE CASCADE` | Asociación 1:N $\rightarrow$ FK en el lado N (`Mazos`). |
| **Carta** *(Superclase)* | `Cartas(id, nombre, costeMana, tipo, textoReglas, imagen, precio, expansionId)`<br>**PK:** `id` | `CREATE TABLE Cartas (id INT PRIMARY KEY AUTO_INCREMENT, nombre VARCHAR(255) NOT NULL, ..., imagen VARCHAR(500), precio DECIMAL(10,2) NOT NULL, ...)` | Jerarquía $\rightarrow$ Estrategia 1: una relación para cada clase de la jerarquía con PK `id`. |
| **pertenece a** *(Carta \* - 1 Expansion)* | **FK:** `expansionId` $\rightarrow$ `Expansiones(id)` en `Cartas` | `expansionId INT NOT NULL, FOREIGN KEY (expansionId) REFERENCES Expansiones(id) ON DELETE RESTRICT ON UPDATE CASCADE` | Asociación 1:N $\rightarrow$ FK en el lado N (`Cartas`). |
| **Tierra** *(Subclase)* | `Tierras(cartaId, esBasica)`<br>**PK:** `cartaId`, **FK:** `cartaId` $\rightarrow$ `Cartas(id)` | `CREATE TABLE Tierras (cartaId INT PRIMARY KEY, esBasica BOOLEAN DEFAULT FALSE, FOREIGN KEY (cartaId) REFERENCES Cartas(id) ON DELETE CASCADE ON UPDATE CASCADE)` | Jerarquía $\rightarrow$ Relación para subclase con PK = FK a la superclase. |
| **Monstruo** *(Subclase)* | `Monstruos(cartaId, fuerza, resistencia)`<br>**PK:** `cartaId`, **FK:** `cartaId` $\rightarrow$ `Cartas(id)` | `CREATE TABLE Monstruos (cartaId INT PRIMARY KEY, fuerza INT NOT NULL, resistencia INT NOT NULL, FOREIGN KEY (cartaId) REFERENCES Cartas(id) ON DELETE CASCADE ON UPDATE CASCADE)` | Jerarquía $\rightarrow$ Relación para subclase con PK = FK a la superclase. |
| **CantidadCartaEnMazo** *(Clase Asoc. M:N)* | `CantidadCartasEnMazos(id, mazoId, cartaId, cantidad)`<br>**PK:** `id`, **AK:** `(mazoId, cartaId)`, **FKs:** `mazoId`, `cartaId` | `CREATE TABLE CantidadCartasEnMazos (id INT PRIMARY KEY AUTO_INCREMENT, mazoId INT NOT NULL, cartaId INT NOT NULL, cantidad INT NOT NULL, UNIQUE (mazoId, cartaId), ...)` | Asociación M:N $\rightarrow$ Relación auxiliar con ID propio, restricción `UNIQUE` y dos FK hacia `Mazos` y `Cartas`. |
| **Coleccion** *(Clase Asoc. M:N)* | `Colecciones(usuarioId, cartaId, CantidadDisponible)`<br>**PK:** `(usuarioId, cartaId)` | `CREATE TABLE Colecciones (usuarioId INT NOT NULL, cartaId INT NOT NULL, CantidadDisponible INT NOT NULL, PRIMARY KEY (usuarioId, cartaId), ...)` | Asociación M:N $\rightarrow$ Relación auxiliar con PK compuesta por ambas FK. |
| **estaBaneada** *(Formato \* - \* Carta)* | `CartasBaneadasFormato(formatoId, cartaId)`<br>**PK:** `(formatoId, cartaId)` | `CREATE TABLE CartasBaneadasFormato (formatoId INT NOT NULL, cartaId INT NOT NULL, PRIMARY KEY (formatoId, cartaId), ...)` | Asociación M:N $\rightarrow$ Relación auxiliar con PK compuesta por ambas FK. |
| **TipoColor** *(Enum en Mazo y Carta)* | `MazoColores(mazoId, tipoColor)`<br>`CartaColores(cartaId, tipoColor)`<br>**PKs:** `(mazoId, tipoColor)` y `(cartaId, tipoColor)` | `tipoColor ENUM('ROJO', 'VERDE', 'BLANCO', 'AZUL', 'NEGRO') NOT NULL, PRIMARY KEY (mazoId, tipoColor) / PRIMARY KEY (cartaId, tipoColor)` | Atributo multivalor $\rightarrow$ Relación auxiliar con PK compuesta para cumplir 1FN. |
| **Reglas de Negocio** *(RN-01 a RN-05)* | Restricciones de integridad sobre el MR | `CREATE OR REPLACE TRIGGER` (`tamaño_minimo_mazo`, `trg_rn02_limite_copias_bi/bu`, `trg_cantidadcarta_insert/update`, `trigger_rn04_limite_colores_carta`, `color_tierras_basicas`) | Implementación de disparadores (`BEFORE INSERT` / `BEFORE UPDATE`) en el SGBD. |
