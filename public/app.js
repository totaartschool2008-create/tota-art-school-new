const cfg=window.TOTA_CONFIG||{};
const $=s=>document.querySelector(s);
const subjects=["Drawing & Sketching","Pencil Drawing & Sketching","Pencil Shading","Only Sketching","Pastel Colour & Painting","Water Colour & Painting","Acrylic Colour Painting","Sketch & Painting","Colouring & Painting","Design & Creative Project","Art & Craft","Typing — Category 1","Typing — Category 2","Typing — Category 3","Canvas Drawing","Canvas Sketching","Canvas Art Line","Standing Drawing, Painting, Sketching & Colouring"];
const courses=["Drawing & Sketching","Pencil Drawing & Sketching","Painting","Pastel Colour & Painting","Water Colour & Painting","Acrylic Colour Painting","Art & Craft","Design & Creative Project","Typing"];
const products=[
 {id:1,name:"Drawing Pencil Set",category:"Pencils",price:120,desc:"Graphite pencils for drawing and sketching."},
 {id:2,name:"Colour Pencil Set",category:"Pencils",price:220,desc:"Colour pencils for creative artwork."},
 {id:3,name:"Charcoal Set",category:"Charcoal",price:180,desc:"Charcoal materials for tonal drawing."},
 {id:4,name:"Pastel Colour Set",category:"Pastels",price:250,desc:"Pastel colours for art practice."},
 {id:5,name:"Water Colour Set",category:"Colours",price:200,desc:"Water colour materials."},
 {id:6,name:"Canvas Board",category:"Canvas",price:150,desc:"Blank canvas board."}
];
let cart=[], selectedRole="";
function setText(id,value){const e=document.getElementById(id);if(e)e.textContent=value||"To be provided";}
setText("topPhone",cfg.phone);setText("topEmail",cfg.email);setText("topAddress",cfg.address);setText("heroAddress",cfg.address);setText("locationText",cfg.address);setText("footerAddress",cfg.address);setText("footerContact",(cfg.phone||"")+(cfg.email?" · "+cfg.email:""));
$("#mapLink").href=cfg.mapsUrl&&cfg.mapsUrl.startsWith("http")?cfg.mapsUrl:"#";
$("#paymentQr").src=cfg.paymentQrImage||"assets/payment-qr-placeholder.svg";
$("#subjects").innerHTML=subjects.map(s=>`<span>${s}</span>`).join("");
$("#courseSelect").innerHTML='<option value="">Select course</option>'+courses.map(s=>`<option>${s}</option>`).join("");
$("#menuBtn").onclick=()=>$("#nav").classList.toggle("open");
$("#themeBtn").onclick=()=>document.body.classList.toggle("dark");
$("#admissionForm").onsubmit=e=>{e.preventDefault();const d=Object.fromEntries(new FormData(e.target));localStorage.setItem("tota_pending_admission",JSON.stringify(d));$("#admissionMsg").textContent="Application details saved in this preview. Continue to QR payment and submit your transaction reference for staff verification. Production submission requires the configured secure backend.";$("#paymentRef").focus();};
$("#submitPayment").onclick=()=>{const ref=$("#paymentRef").value.trim();if(!ref){$("#paymentStatus").textContent="Please enter the transaction reference.";return;}$("#paymentStatus").textContent="Reference submitted for verification (preview only). Status: Pending Review. It is not marked paid until authorized staff verify it.";};
function renderProducts(){ $("#products").innerHTML=products.map(p=>`<article><span class="eyebrow">${p.category}</span><h3>${p.name}</h3><p>${p.desc}</p><strong>₹${p.price}</strong><p><button class="btn addcart" data-id="${p.id}">Add to Cart</button></p></article>`).join("");document.querySelectorAll(".addcart").forEach(b=>b.onclick=()=>{const p=products.find(x=>x.id==b.dataset.id);cart.push(p);renderCart();});}
function renderCart(){ $("#cartItems").innerHTML=cart.length?cart.map((p,i)=>`${i+1}. ${p.name} — ₹${p.price}`).join("<br>"):"Your cart is empty."; }
renderProducts();
$("#orderBtn").onclick=()=>{$("#orderMsg").textContent=cart.length?"Order request preview created. Production checkout will collect delivery details and use QR payment with staff verification.":"Add at least one product first.";};
document.querySelectorAll(".portal").forEach(b=>b.onclick=()=>{selectedRole=b.dataset.role;$("#loginArea").classList.remove("hidden");$("#dashboard").classList.add("hidden");$("#loginTitle").textContent=selectedRole+" Login";$("#loginArea").scrollIntoView({behavior:"smooth"});});
$("#loginForm").onsubmit=e=>{e.preventDefault();const u=new FormData(e.target).get("user");$("#loginArea").classList.add("hidden");const dash=$("#dashboard");dash.classList.remove("hidden");dash.innerHTML=`<h2>${selectedRole} Dashboard Preview</h2><p>Signed-in preview for <b>${u}</b>. This is not secure authentication and must not be used with real records.</p><div class="cards three"><article><b>Student Records</b><p>View and manage permitted student information.</p></article><article><b>Fees & Payments</b><p>Pending QR references and verified receipts.</p></article><article><b>Notices & Academics</b><p>Notices, courses, attendance and results.</p></article><article><b>Certificates & ID</b><p>Review applications and issue approved documents.</p></article><article><b>Tota Art Gallery</b><p>Manage products, stock and orders.</p></article><article><b>Reports</b><p>Role-specific reports and summaries.</p></article></div><button class="btn" id="logout">Logout</button>`;$("#logout").onclick=()=>{dash.classList.add("hidden");$("#loginArea").classList.remove("hidden");};};

// Institutional document upload workflow — local preview only; secure backend storage is still required.
const previewDocBtn=document.getElementById("previewDoc");
if(previewDocBtn){previewDocBtn.onclick=()=>{const file=document.getElementById("docFile").files[0];const category=document.getElementById("docCategory").value;const number=document.getElementById("docNumber").value.trim();const date=document.getElementById("docDate").value;const isPublic=document.getElementById("docPublic").checked;const msg=document.getElementById("docUploadMsg");if(!file){msg.textContent="Please select a PDF or image first.";return;}if(category==="PAN / Tax Documents" && isPublic){msg.textContent="PAN / Tax documents must remain private. Public display is disabled for this category.";document.getElementById("docPublic").checked=false;return;}msg.textContent=`Preview record: ${category} · ${file.name} · Number: ${number||"Not entered"} · Issue date: ${date||"Not entered"} · Visibility: ${isPublic?"Public after approval":"Admin only"}. File is not uploaded to a server in this demo.`;};}
