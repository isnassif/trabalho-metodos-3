from pathlib import Path
import csv, math, textwrap
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.backends.backend_pdf import PdfPages
from matplotlib.patches import Rectangle
from matplotlib.font_manager import FontProperties
import pypdfium2 as pdfium

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'resultados'
QA = ROOT / 'tmp' / 'revisao_relatorio'
QA.mkdir(parents=True, exist_ok=True)
plt.rcParams.update({'font.family':'DejaVu Sans', 'pdf.fonttype':42})
W,H=595.28,841.89
L,R=43,552
def read(name):
    with (OUT/name).open(encoding='utf-8-sig',newline='') as f: return list(csv.DictReader(f))
a,b=read('tabela_etapa1.csv'),read('tabela_etapa2.csv')
p2,p05=read('pontos_rk4_h2.csv'),read('pontos_rk4_h05.csv')
def fmt(x,d=8):return f'{float(x):.{d}f}'.replace('.',',')
exact=5*(1-math.exp(-1.92))
theta=5*(12-6.25*(1-math.exp(-1.92)))

# Conferência independente das recorrências e das quadraturas dos CSVs.
def solve(h,order):
    y=0.; values=[y]
    f=lambda y: .8-.16*y
    for _ in range(round(12/h)):
        k1=f(y)
        if order==1: y+=h*k1
        elif order==2: y+=h*(k1+f(y+h*k1))/2
        elif order==3:
            k2=f(y+h*k1/2); k3=f(y-h*k1+2*h*k2)
            y+=h*(k1+4*k2+k3)/6
        else:
            k2=f(y+h*k1/2); k3=f(y+h*k2/2); k4=f(y+h*k3)
            y+=h*(k1+2*k2+2*k3+k4)/6
        values.append(y)
    return values
orders={'Euler':1,'Heun':2,'Ponto Medio':2,'RK3':3,'RK4':4}
for row in a:
    v=solve(float(row['h_s']),orders[row['metodo']])[-1]
    assert abs(v-float(row['omega_12_rad_s']))<1e-12
    assert abs(100*abs(v-exact)/exact-float(row['erro_relativo_percentual']))<1e-10
for row in b:
    h=float(row['h_rk4_s']); y=solve(h,4); n=len(y)-1; rule=row['regra']
    if 'Simples' in rule:
        if rule.startswith('Trapezio'): val=6*(y[0]+y[-1])
        elif '1/3' in rule: val=2*(y[0]+4*y[n//2]+y[-1])
        else: val=1.5*(y[0]+3*y[n//3]+3*y[2*n//3]+y[-1])
    elif rule.startswith('Trapezio'): val=h*(y[0]/2+sum(y[1:-1])+y[-1]/2)
    elif '1/3' in rule: val=h/3*(y[0]+y[-1]+sum((4 if i%2 else 2)*y[i] for i in range(1,n)))
    else: val=3*h/8*(y[0]+y[-1]+sum((2 if i%3==0 else 3)*y[i] for i in range(1,n)))
    assert abs(val-float(row['theta_rad']))<1e-11

def page(num):
    fig=plt.figure(figsize=(W/72,H/72),dpi=150)
    ax=fig.add_axes([0,0,1,1]); ax.set_xlim(0,W); ax.set_ylim(0,H); ax.axis('off')
    ax.text(L, H-35,'MÉTODOS COMPUTACIONAIS  |  GRUPO 7',fontsize=8,color='#555555')
    ax.text(R,29,str(num)+' / 3',fontsize=8,color='#555555',ha='right')
    return fig,ax
def text(ax,x,y,s,size=10.3,bold=False,va='top',ha='left'):
    return ax.text(x,y,s,fontsize=size,weight='bold' if bold else 'normal',va=va,ha=ha)
def para(ax,y,s,size=10.3,leading=15,width=R-L):
    # Wrap using actual font metrics, preserving paragraph boundaries.
    fig=ax.figure; fig.canvas.draw(); renderer=fig.canvas.get_renderer()
    fp=FontProperties(family='DejaVu Sans',size=size)
    maxpx=width*fig.dpi/72
    for paragraph in s.split('\n'):
        line=''
        for word in paragraph.split():
            trial=(line+' '+word).strip()
            if line and renderer.get_text_width_height_descent(trial,fp,False)[0]>maxpx:
                text(ax,L,y,line,size); y-=leading;line=word
            else:line=trial
        text(ax,L,y,line,size);y-=leading
    return y
def table(ax,top,rows,widths,header_h=30,row_h=24,size=9):
    y=top
    for i,row in enumerate(rows):
        height=header_h if i==0 else row_h
        x=L
        for j,(value,width) in enumerate(zip(row,widths)):
            fill='#e8edf2' if i==0 else ('#f7f8fa' if i%2==0 else 'white')
            ax.add_patch(Rectangle((x,y-height),width,height,facecolor=fill,edgecolor='#d9d9d9',lw=.6))
            text(ax,x+width/2,y-height/2,str(value),size,i==0,va='center',ha='center')
            x+=width
        y-=height
    return y

q1=('Não. Ao reduzir h em quatro vezes, o erro de Euler caiu cerca de 4,2 vezes '
    '(5,5941% → 1,3392%); em Heun e Ponto Médio, 19,5 vezes (0,7296% → 0,0374%); '
    'no RK3, 77,5 vezes; e no RK4, 313 vezes (0,003767% → 0,000012%). '
    'Esses resultados são compatíveis com erros globais de ordens 1, 2, 3 e 4, '
    'respectivamente; os fatores teóricos 4, 16, 64 e 256 são limites assintóticos.')
q2=('Não houve diferença relevante: Heun e Ponto Médio tiveram o mesmo erro '
    '(0,7296% com h = 2 s e 0,0374% com h = 0,5 s). Como f(ω) = 0,8 − 0,16ω é afim, '
    'ambos produzem a atualização ωₙ₊₁ = ωₙ + h f(ωₙ) − 0,08h² f(ωₙ). '
    'Portanto, geram as mesmas velocidades, salvo arredondamento, e têm o mesmo '
    'comportamento de estabilidade neste modelo; nenhum foi mais estável com h = 2 s.')
q3=('É mais vantajoso usar Simpson 1/3 Composto com n = 6: foram obtidos '
    '33,32789226 rad e erro de 0,010727% com apenas 7 pontos. O Trapézio Composto '
    'com n = 24 usou 25 pontos e apresentou 33,31723935 rad, com erro de 0,042687%. '
    'Assim, Simpson entregou erro cerca de quatro vezes menor com menos pontos. '
    'Para funções suaves, suas ordens de erro de quadratura são O(h⁴) e O(h²), respectivamente.')
q4=('Não. Simpson 1/3 integra as velocidades fornecidas e não corrige os erros '
    'gerados por Euler. Com h = 2 s, Euler superestima a velocidade final em 5,5941%, '
    'e os erros dos pontos também afetam o deslocamento angular calculado. '
    'Uma quadratura mais precisa reduz seu próprio erro de integração, mas não elimina '
    'o erro que já está presente na solução numérica da EDO.')

pdf=OUT/'Relatorio_Motor_CC_Grupo_7.pdf'
with PdfPages(pdf,metadata={'Title':'Dinâmica de um motor CC Grupo 7','Author':'Grupo 7','Subject':'EDO e integração numérica'}) as book:
    fig,ax=page(1)
    text(ax,L,787,'Dinâmica de um motor CC',19,True)
    text(ax,L,758,'Etapa 1  Resolução numérica da EDO',12,True)
    y=para(ax,735,'Grupo 7  •  J = 4,0 + 0,5 × 7 = 7,5 kg·m². Torque τ = 6 N·m e atrito viscoso b = 1,2 N·m·s/rad. Condição inicial ω(0) = 0; intervalo de 0 a 12 s.')
    y=para(ax,y-5,'Modelo: dω/dt = 0,8 − 0,16ω. Solução analítica: ω(t) = 5(1 − e⁻⁰·¹⁶ᵗ). Valor de referência: ω(12) = 4,26696519 rad/s.')
    text(ax,L,y-10,'Tabela 1  Velocidade final e erro relativo percentual',10.3,True)
    rows=[['Método','ω(12) [rad/s]\nh = 2 s','Erro [%]\nh = 2 s','ω(12) [rad/s]\nh = 0,5 s','Erro [%]\nh = 0,5 s']]
    for i in range(5):
        r,s=a[i],a[i+5]
        rows.append([r['metodo'].replace('Medio','Médio'),fmt(r['omega_12_rad_s']),fmt(r['erro_relativo_percentual'],6),fmt(s['omega_12_rad_s']),fmt(s['erro_relativo_percentual'],6)])
    bottom=table(ax,y-30,rows,[94,116,83,123,93],header_h=35,row_h=25,size=9)
    text(ax,L,bottom-14,'Erro relativo (%) = 100 × |valor numérico − valor exato| / |valor exato|.',8.5)
    text(ax,L,bottom-45,'Figura 1  Velocidade angular com h = 2 s e solução analítica',10.3,True)
    img=plt.imread(OUT/'grafico_etapa1.png')
    ia=fig.add_axes([L/W,91/H,(R-L)/W,306/H]);ia.imshow(img);ia.axis('off')
    para(ax,72,'Heun e Ponto Médio se sobrepõem. O RK4 apresenta a maior precisão nas duas malhas.',8.7,leading=12)
    book.savefig(fig);plt.close(fig)

    fig,ax=page(2)
    text(ax,L,787,'Etapa 2  Deslocamento angular',16,True)
    para(ax,758,'A integração usa exclusivamente os pontos discretos do RK4. A integral exata é θ = 5[12 − 6,25(1 − e⁻¹·⁹²)] = 33,33146757 rad.',10.3,15)
    text(ax,L,711,'Tabela 2  Integração dos pontos do RK4 e erros relativos',10.3,True)
    rows=[['Regra','h RK4\n[s]','Pontos\nusados','θ [rad]','Erro [%]']]
    for r in b:
        rule=r['regra'].replace('Trapezio','Trapézio').replace('Composto','composto').replace('Simples','simples')
        rows.append([rule,fmt(r['h_rk4_s'],1),r['pontos_usados'],fmt(r['theta_rad']),fmt(r['erro_relativo_percentual'],8)])
    table(ax,693,rows,[190,51,56,108,104],header_h=31,row_h=23,size=8.6)
    para(ax,442,'Nas regras simples, usam-se apenas t = 0 e 12 (Trapézio); 0, 6 e 12 (Simpson 1/3); e 0, 4, 8 e 12 (Simpson 3/8). Nas compostas, usam-se todos os pontos da malha.',8.6,12)
    text(ax,L,405,'Pontos discretos do RK4 com h = 2 s  n = 6',10.3,True)
    rows=[['t [s]']+[str(int(float(r['t_s']))) for r in p2],['ω [rad/s]']+[fmt(r['omega_rad_s']) for r in p2]]
    table(ax,386,rows,[68]+[63]*7,header_h=19,row_h=21,size=8.1)
    text(ax,L,329,'Pontos discretos do RK4 com h = 0,5 s  n = 24',10.3,True)
    rows=[['t [s]','ω [rad/s]','t [s]','ω [rad/s]']]
    for i in range(13):
        left=p05[i]; right=p05[i+13] if i+13<len(p05) else None
        rows.append([fmt(left['t_s'],1),fmt(left['omega_rad_s']),fmt(right['t_s'],1) if right else '',fmt(right['omega_rad_s']) if right else ''])
    table(ax,311,rows,[72,182.5,72,182.5],header_h=20,row_h=18,size=8.5)
    para(ax,49,'As tabelas exibem valores arredondados; os cálculos usam a precisão completa dos vetores.',8,11)
    book.savefig(fig);plt.close(fig)

    fig,ax=page(3)
    text(ax,L,787,'Etapa 3  Análise crítica',16,True)
    y=746
    for title,answer in [('1  Ordem de convergência da EDO',q1),('2  Comparação entre Heun e Ponto Médio',q2),('3  Custo computacional e precisão da integração',q3),('4  Propagação de erro',q4)]:
        text(ax,L,y,title,11,True); y=para(ax,y-25,answer,10.2,15)-27
    book.savefig(fig);plt.close(fig)

doc=pdfium.PdfDocument(str(pdf))
assert len(doc)==3
for i,page in enumerate(doc):
    page.render(scale=1.5).to_pil().save(QA/f'pagina_{i+1}.png')
    extracted=page.get_textpage().get_text_range()
    assert 'GRUPO 7' in extracted
    (QA/f'pagina_{i+1}.txt').write_text(extracted,encoding='utf-8')

md=['# Dinâmica de um motor CC\n\nGrupo 7 — J = 7,5 kg·m².\n',
    '## Etapa 1\n\ndω/dt = 0,8 − 0,16ω; ω(0) = 0.\n\nω(t) = 5(1 − e^(−0,16t)); ω(12) = 4,26696519 rad/s.\n',
    '![Gráfico comparativo](resultados/grafico_etapa1.png)\n',
    '| Método | h = 2 s ω(12) | Erro (%) | h = 0,5 s ω(12) | Erro (%) |\n|---|---:|---:|---:|---:|']
for i in range(5):
    r,s=a[i],a[i+5]
    md.append('| '+' | '.join([r['metodo'].replace('Medio','Médio'),fmt(r['omega_12_rad_s']),fmt(r['erro_relativo_percentual'],6),fmt(s['omega_12_rad_s']),fmt(s['erro_relativo_percentual'],6)])+' |')
md.extend(['\n## Etapa 2\n\nθ exato = 33,33146757 rad. Integração exclusiva dos pontos RK4.\n',
           '| Regra | h RK4 (s) | Pontos usados | θ (rad) | Erro (%) |\n|---|---:|---:|---:|---:|'])
for r in b: md.append('| '+' | '.join([r['regra'].replace('Trapezio','Trapézio'),fmt(r['h_rk4_s'],1),r['pontos_usados'],fmt(r['theta_rad']),fmt(r['erro_relativo_percentual'],8)])+' |')
for title,points in [('h = 2 s',p2),('h = 0,5 s',p05)]:
    md.extend(['\n### Pontos do RK4 com '+title+'\n','| t (s) | ω (rad/s) |\n|---:|---:|'])
    md.extend('| '+fmt(r['t_s'],1)+' | '+fmt(r['omega_rad_s'])+' |' for r in points)
md.append('\n## Etapa 3\n')
for i,q in enumerate([q1,q2,q3,q4],1):md.append(f'### Questão {i}\n\n{q}\n')
(ROOT/'relatorio_motor_cc_grupo7.md').write_text('\n'.join(md),encoding='utf-8')
print('Conferidos 10 resultados da EDO e 9 integrais. PDF com 3 páginas:',pdf)
