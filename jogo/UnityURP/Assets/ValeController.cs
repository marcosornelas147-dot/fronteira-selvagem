using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;
using UnityEngine.SceneManagement;

// Versão inicial para URP. As coordenadas Z do jogo são espelhadas na exportação.
public class ValeController : MonoBehaviour
{
    [Serializable] class Partida {
        public Vector3 ponto=new Vector3(0,0,-23);
        public Vector3[] bichos=new Vector3[4];
        public float vida=100,hora=15.1f,perseguicao,folego=100;
        public int dinheiro=32,honra,capitulo,arma,carnes,qualidade=1;
        public bool frete,caca;
        public int[] pente={6,8,2,1,1},reserva={42,30,18,19,0};
    }
    Partida estado=new Partida();
    readonly Transform[] cavalos=new Transform[4], moradores=new Transform[10], fauna=new Transform[6], armas=new Transform[5];
    readonly Vector3[] inicio=new Vector3[10];
    readonly int[] capacidade={6,8,2,1,1}, dano={42,95,108,72,61}, alcance={55,106,23,49,3};
    readonly string[] nomes={"Revólver Brasa","Rifle Andor","Escopeta Breu","Arco de ipê","Faca Lume"};
    readonly string[] niveis={"Baixo","Médio","Alto","Ultra"};
    readonly string[] nomesCavalos={"Faísca","Névoa","Carvão","Carroça"};
    readonly Dictionary<Transform,int> saude=new Dictionary<Transform,int>();
    readonly Vector3 acampamento=new Vector3(10,0,46), estabulo=new Vector3(5.5f,0,-20);
    Transform heroi,lei,vigia;
    Camera visao;
    Light sol;
    AudioSource som;
    int sela=-1;
    bool pausa,escolha,mira;
    Vector2 comando,origem;
    int toque=-1;
    float giro,altura=6,passo,disparo,recarga,tiroInimigo,aviso,autosave;
    string mensagem="";
    const string Chave="FS.urp.1";
    static float Dist(Vector3 p,Vector3 q) {p.y=q.y=0;return Vector3.Distance(p,q);}
    static float Solo(float x,float z) {
        z=-z;
        float d=Mathf.SmoothStep(0,1,Mathf.InverseLerp(30,74,Mathf.Max(Mathf.Abs(x)*1.71f,Mathf.Abs(z))));
        float h=(Mathf.Sin(x*.094f)*1.44f+Mathf.Sin(z*.143f)*.99f+Mathf.Sin(x*.201f+z*.071f)*.5f+Mathf.Cos(z*.053f)*.76f)*d;
        return Mathf.Max(-1.57f,Mathf.Lerp(-2.1f,h,Mathf.SmoothStep(0,1,Mathf.InverseLerp(6,14,Mathf.Abs(z+95)))));
    }
    static void Posicionar(Transform a,Vector3 ponto) {ponto.y=Solo(ponto.x,ponto.z); a.position=ponto;}
    void Dizer(string msg) {mensagem=msg;aviso=3;}
    void Som(string s) {som.PlayOneShot(Resources.Load<AudioClip>(s),.65f);}
    void Start() {
        var cena=SceneManager.GetActiveScene();
        var todos=new Dictionary<string,Transform>();
        foreach(var o in cena.GetRootGameObjects())
            foreach(var tf in o.GetComponentsInChildren<Transform>(true)) todos[tf.name]=tf;
        visao=Camera.main; visao.nearClipPlane=.08f;
        sol=RenderSettings.sun; som=gameObject.AddComponent<AudioSource>();
        heroi=todos["Nilo"]; lei=todos["Lei0"]; vigia=todos["Vigia"];
        saude[vigia]=78;saude[lei]=80;
        for(int i=0;i<4;i++) {cavalos[i]=todos["Montaria"+i];estado.bichos[i]=cavalos[i].position;}
        for(int i=0;i<5;i++) armas[i]=todos["Arma"+i];
        for(int i=0;i<6;i++) {fauna[i]=todos["Cervo"+i];saude[fauna[i]]=52;}
        for(int i=0;i<10;i++) {moradores[i]=todos["Morador"+i];inicio[i]=moradores[i].position;}
        if(PlayerPrefs.HasKey(Chave)) estado=JsonUtility.FromJson<Partida>(PlayerPrefs.GetString(Chave));
        Posicionar(heroi,estado.ponto);
        for(int i=0;i<4;i++) cavalos[i].position=estado.bichos[i];
        vigia.gameObject.SetActive(estado.capitulo==0);
        if(estado.perseguicao>0) Procurar();
        Configurar(); CameraJogo();
    }
    void Configurar() {
        int k=estado.qualidade;
        var urp=GraphicsSettings.currentRenderPipeline as UniversalRenderPipelineAsset;
        if(urp) {urp.renderScale=new[]{.5f,.7f,.85f,1}[k];urp.shadowDistance=20+k*11;}
        sol.shadows=k==0?LightShadows.None:LightShadows.Soft;
        visao.farClipPlane=150+70*k;
        Application.targetFrameRate=k<2?30:60;
    }
    void Salvar() {
        if(!heroi)return;
        estado.ponto=heroi.position;
        for(int i=0;i<4;i++) estado.bichos[i]=cavalos[i].position;
        PlayerPrefs.SetString(Chave,JsonUtility.ToJson(estado)); PlayerPrefs.Save(); autosave=0;
    }
    void OnApplicationPause(bool parado) {if(parado) Salvar();}
    void OnApplicationQuit() {Salvar();}
    void Procurar() {
        estado.perseguicao=30;saude[lei]=80;
        lei.gameObject.SetActive(true);
        Posicionar(lei,heroi.position+heroi.forward*11+Vector3.left*2);
    }
    int Proximo() {
        float menor=2.6f; int escolhido=-1;
        for(int i=0;i<4;i++) {
            float d=Dist(heroi.position,cavalos[i].position);
            if(d<menor){menor=d;escolhido=i;}
        }
        return escolhido;
    }
    void Usar() {
        if(sela>=0) {sela=-1; Posicionar(heroi,heroi.position+heroi.right*1.4f);return;}
        sela=Proximo();
        if(sela>=0) {
            heroi.position=cavalos[sela].position;
            if(sela>0 && !(sela==3&&estado.frete)){estado.honra-=5;Procurar();}
            Dizer(nomesCavalos[sela]);return;
        }
        if(Dist(heroi.position,acampamento)<4) {
            estado.hora=6.8f; estado.vida=100;Salvar();Dizer("Descanso • partida salva");
        }
    }
    void Troca() {estado.arma=(estado.arma+1)%5;recarga=0;Som("ferro");}
    void Carregar() {
        int i=estado.arma;
        if(recarga<=0&&estado.pente[i]<capacidade[i]&&estado.reserva[i]>0) {recarga=1.3f;Som("ferro");}
    }
    void Atirar() {
        int i=estado.arma;
        if(disparo>0||recarga>0)return;
        if(estado.pente[i]==0){Carregar();return;}
        if(i<4) estado.pente[i]--;
        disparo=i==0?.32f:.6f;
        Som(i<3?"tiro"+i:"arco");
        float melhor=.162f;Transform alvo=null;
        foreach(var a in saude.Keys) {
            if(!a.gameObject.activeSelf||Dist(heroi.position,a.position)>alcance[i])continue;
            Vector3 q=visao.WorldToViewportPoint(a.position+Vector3.up);
            float erro=Vector2.Distance(new Vector2(q.x,q.y),Vector2.one*.5f);
            if(q.z>0&&erro<melhor){melhor=erro;alvo=a;}
        }
        altura-=1.5f;
        if(!alvo)return;
        saude[alvo]-=dano[i];
        if(saude[alvo]>0){Dizer("Acerto");return;}
        alvo.gameObject.SetActive(false);
        if(alvo==vigia){estado.capitulo=1; Dizer("Livro das águas recuperado");}
        else if(alvo==lei){estado.honra-=10;estado.perseguicao=0;}
        else {estado.carnes++;Dizer("Carne coletada");}
    }
    void Entrada() {
        comando=Vector2.zero;
        if(Input.GetKey(KeyCode.W))comando.y++;
        if(Input.GetKey(KeyCode.S))comando.y--;
        if(Input.GetKey(KeyCode.A))comando.x--;
        if(Input.GetKey(KeyCode.D))comando.x++;
        if(Input.GetMouseButton(1)){giro+=Input.GetAxis("Mouse X")*4;altura-=Input.GetAxis("Mouse Y")*3;}
        foreach(var t in Input.touches) {
            if(t.phase==TouchPhase.Began && t.position.x<Screen.width*.37f) {toque=t.fingerId;origem=t.position;}
            if(t.phase==TouchPhase.Ended||t.phase==TouchPhase.Canceled) {if(toque==t.fingerId)toque=-1; continue;}
            if(t.fingerId==toque) comando=(t.position-origem)/(Screen.height*.14f);
            else if(t.position.x<Screen.width*.8f){giro+=t.deltaPosition.x*.17f;altura-=t.deltaPosition.y*.17f;}
        }
        altura=Mathf.Clamp(altura,-26,51);comando=Vector2.ClampMagnitude(comando,1);
        if(Input.GetKeyDown(KeyCode.E))Usar();
        if(Input.GetKeyDown(KeyCode.Q))Troca();
        if(Input.GetKeyDown(KeyCode.R))Carregar();
        if(Input.GetKey(KeyCode.Space))Atirar();
    }
    void CameraJogo() {
        Quaternion rot=Quaternion.Euler(altura,giro,0);
        float y=sela>=0?2.87f:1.48f;
        var p=heroi.position+Vector3.up*y+rot*new Vector3(-.66f,0,mira?-1.9f:(sela<0?-3.2f:-5.4f));
        p.y=Mathf.Max(p.y,Solo(p.x,p.z)+.52f);
        visao.transform.SetPositionAndRotation(p,rot); visao.fieldOfView=mira?43:58;
    }
    void Mover(float dt) {
        Vector3 v=Quaternion.Euler(0,giro,0)*new Vector3(comando.x,0,comando.y);
        float vel=sela<0?5:(estado.folego<=0?5:(sela==3?8:12+sela));
        if(v.sqrMagnitude>.01f) heroi.rotation=Quaternion.Slerp(heroi.rotation,Quaternion.LookRotation(v),dt*9);
        Vector3 q=heroi.position+v*(vel*dt);
        q.x=Mathf.Clamp(q.x,-150,150); q.z=Mathf.Clamp(q.z,-150,150);
        if(Mathf.Abs(q.x)>6.55f&&Mathf.Abs(q.x)<16&&q.z>=-25&&q.z<=29) q.x=heroi.position.x;
        Posicionar(heroi,q);
        passo+=dt*v.magnitude*10;
        float lift=sela<0?0:(sela==3?.31f:.695f);
        var corpo=heroi.Find("Corpo");
        corpo.localPosition=Vector3.up*(.92f+lift+.032f*Mathf.Abs(Mathf.Sin(passo)));
        foreach(int j in new[]{-1,1}) {
            var leg=heroi.Find("Perna"+j);
            leg.localPosition=new Vector3(leg.localPosition.x,.92f+lift,0);
            leg.localEulerAngles=sela>=0?new Vector3(-52,0,j*33):new Vector3(39*j*Mathf.Sin(passo)*v.magnitude,0,0);
            leg.Find("Canela").localEulerAngles=Vector3.right*(sela<0?0:46);
            corpo.Find("Braco"+j).localEulerAngles=Vector3.right*(mira||disparo>.1f?-81:(sela<0?-34*j*Mathf.Sin(passo)*v.magnitude:-48));
        }
        if(sela<0)return;
        estado.folego=Mathf.Clamp(estado.folego+dt*(v.magnitude>.1f?-3:9),0,100);
        var b=cavalos[sela];b.SetPositionAndRotation(heroi.position,heroi.rotation);
        var horse=sela==3?b.Find("Tiro"):b;
        for(int j=-1;j<=1;j+=2)for(int k=-1;k<=1;k+=2) {
            horse.Find("Dorso/Pata"+j+k).localEulerAngles=Vector3.right*(31*j*k*Mathf.Sin(passo)*v.magnitude);
            if(sela==3)b.Find("Roda"+j+k).Rotate(vel*dt*94*v.magnitude,0,0);
        }
    }
    void Update() {
        if(Input.GetKeyDown(KeyCode.Escape)) pausa=!pausa;
        if(pausa||escolha)return;
        float dt=Time.deltaTime;
        if((autosave+=dt)>=24)Salvar();
        aviso-=dt; disparo-=dt;tiroInimigo-=dt;
        if(recarga>0&&(recarga-=dt)<=0) {
            int i=estado.arma, n=Mathf.Min(estado.reserva[i],capacidade[i]-estado.pente[i]);
            estado.pente[i]+=n; estado.reserva[i]-=n;
        }
        Entrada();Mover(dt);CameraJogo();
        for(int i=0;i<5;i++)armas[i].gameObject.SetActive(i==estado.arma);
        estado.hora=(estado.hora+dt*.029f)%24;
        sol.transform.eulerAngles=new Vector3((estado.hora-6)*15,-43,0);
        sol.intensity=Mathf.Clamp01(Mathf.Sin((estado.hora-6)*Mathf.PI/12))*1.14f;
        for(int i=0;i<10;i++) {
            var p=inicio[i]+Vector3.forward*Mathf.Sin(Time.time*.4f+i)*2;
            moradores[i].LookAt(p);moradores[i].position=p;
        }
        foreach(var a in fauna) if(a.gameObject.activeSelf&&Dist(heroi.position,a.position)<9) {
            var away=a.position-heroi.position; away.y=0; a.forward=away.normalized;
            Posicionar(a,a.position+a.forward*dt*4);
        }
        if(estado.perseguicao>0) {
            estado.perseguicao-=dt;
            if(Dist(lei.position,heroi.position)>4)Posicionar(lei,Vector3.MoveTowards(lei.position,heroi.position,dt*5));
            if(estado.perseguicao<=0)lei.gameObject.SetActive(false);
        }
        foreach(var a in new[]{lei,vigia}) if(a.gameObject.activeSelf&&Dist(heroi.position,a.position)<15) {
            a.LookAt(heroi);
            if(tiroInimigo<=0){estado.vida-=12;Som("tiro0");tiroInimigo=2.3f;}
        }
        if(estado.vida<=0){estado.vida=100;estado.dinheiro=Math.Max(0,estado.dinheiro-8);sela=-1;estado.perseguicao=0;lei.gameObject.SetActive(false);Posicionar(heroi,acampamento);}
        if(!estado.frete&&sela==3&&Dist(heroi.position,estabulo)<4.6f) {
            estado.frete=true;estado.dinheiro+=22;estado.perseguicao=0;lei.gameObject.SetActive(false);Dizer("Frete sem dono concluído");
        }
        if(Dist(heroi.position,acampamento)<4) {
            if(!estado.caca&&estado.carnes>0){estado.caca=true;estado.carnes--;estado.dinheiro+=14;Dizer("Carne para o rancho concluída");}
            if(estado.capitulo==1)escolha=true;
        }
    }
    void Finalizar(int h,int dinheiro) {
        estado.honra+=h; estado.dinheiro+=dinheiro; estado.capitulo=2;escolha=false;Salvar();
    }
    bool Botao(float x,float y,string s,float w=175) => GUI.Button(new Rect(x,y,w,62),s);
    void OnGUI() {
        GUI.matrix=Matrix4x4.Scale(new Vector3(Screen.width/1280f,Screen.height/720f,1));
        GUI.skin.button.fontSize=21; GUI.skin.box.fontSize=21;
        if(escolha) {
            GUI.Box(new Rect(300,390,680,180),"Lia — Quem vai dar de beber ao vale?");
            if(Botao(323,468,"Entregar ao povo",300)) Finalizar(15,18);
            if(Botao(653,468,"Vender a Bentes",300)) Finalizar(-12,75);
            return;
        }
        if(pausa) {
            GUI.Box(new Rect(390,164,500,396),"Fronteira Selvagem");
            if(Botao(435,230,"Qualidade   •   "+niveis[estado.qualidade],410)){estado.qualidade=(estado.qualidade+1)%4;Configurar();}
            if(Botao(435,314,"Salvar",410)){Salvar();Dizer("Partida salva");}
            if(Botao(435,398,"Continuar",410))pausa=false;
            return;
        }
        string objetivo=estado.capitulo==0?"Derrube o vigia ao norte":estado.capitulo==1?"Leve o livro à fogueira":"O livro das águas • concluída";
        GUI.Box(new Rect(24,20,415,78),objetivo+"\nVida "+(int)estado.vida+"    $ "+estado.dinheiro+"    Honra "+estado.honra);
        if(estado.perseguicao>0)GUI.Box(new Rect(495,21,300,47),"PROCURADO   "+(int)estado.perseguicao+" s");
        if(aviso>0)GUI.Box(new Rect(388,528,495,45),mensagem);
        GUI.Box(new Rect(850,22,275,54),recarga>0?"Recarregando":nomes[estado.arma]+"   "+estado.pente[estado.arma]);
        GUI.Box(new Rect(636,356,8,8),"");
        if(Botao(1145,20,"Pausa",111)) pausa=true;
        if(Botao(1070,630,"Atirar")) Atirar();
        if(Botao(1070,552,"Mirar")) mira=!mira;
        if(Botao(1070,474,"Arma")) Troca();
        if(Botao(1070,396,"Recarregar")) Carregar();
        if(Botao(505,630,sela>=0?"Descer":Proximo()>=0?"Tomar "+nomesCavalos[Proximo()]:"Descansar",268)) Usar();
        GUI.Box(new Rect(42,585,255,87),sela<0?"Arraste para andar":"Fôlego   "+(int)estado.folego);
    }
}
