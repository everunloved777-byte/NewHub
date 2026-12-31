-- ModuleScript | Nome: EBConfig | Local: ReplicatedStorage
-- Aqui você muda patentes, tempos de CDP, divisões e permissões.

local MIN, HORA = 60, 3600

local C = {}

-- ORDEM: da MENOR para a MAIOR. Para criar patente nova, é só inserir uma linha.
-- A "sigla" é o que fica salvo no DataStore: não mude siglas depois de lançar o jogo.
C.Patentes = {
	{sigla = "CI",      nome = "CIDADÃO",                           cdp = 0},
	{sigla = "REC",     nome = "RECRUTA",                           cdp = 0},
	{sigla = "SD",      nome = "SOLDADO",                           cdp = 0},
	{sigla = "CB",      nome = "CABO",                              cdp = 0},
	{sigla = "T-SGT",   nome = "TERCEIRO SARGENTO",                 cdp = 20 * MIN},
	{sigla = "S-SGT",   nome = "SEGUNDO SARGENTO",                  cdp = 30 * MIN},
	{sigla = "P-SGT",   nome = "PRIMEIRO SARGENTO",                 cdp = 45 * MIN},
	{sigla = "SUB",     nome = "SUBTENENTE",                        cdp = 1 * HORA},
	{sigla = "CDT",     nome = "CADETE",                            cdp = 90 * MIN},
	{sigla = "ASP-O",   nome = "ASPIRANTE A OFICIAL",               cdp = 2 * HORA},
	{sigla = "2-TNT",   nome = "SEGUNDO-TENENTE",                   cdp = 3 * HORA},
	{sigla = "1-TNT",   nome = "PRIMEIRO-TENENTE",                  cdp = 4 * HORA},
	{sigla = "CAP",     nome = "CAPITÃO",                           cdp = 6 * HORA},
	{sigla = "MAJ",     nome = "MAJOR",                             cdp = 8 * HORA},
	{sigla = "TEN-CEL", nome = "TENENTE CORONEL",                   cdp = 12 * HORA},
	{sigla = "CEL",     nome = "CORONEL",                           cdp = 16 * HORA},
	{sigla = "GEN-BDA", nome = "GENERAL DE BRIGADA",                cdp = 24 * HORA},
	{sigla = "GEN-DIV", nome = "GENERAL DE DIVISÃO",                cdp = 36 * HORA},
	{sigla = "GEN-EX",  nome = "GENERAL DE EXÉRCITO",               cdp = 48 * HORA},
	{sigla = "SCMT",    nome = "SUBCOMANDANTE",                     cdp = 60 * HORA},
	{sigla = "CMT",     nome = "COMANDANTE",                        cdp = 72 * HORA},
	{sigla = "V-PRES",  nome = "VICE PRESIDENTE",                   cdp = 84 * HORA},
	{sigla = "PRES",    nome = "PRESIDENTE",                        cdp = 96 * HORA},
	{sigla = "EM",      nome = "ELITE MILITAR",                     cdp = 108 * HORA},
	{sigla = "ES",      nome = "ELITE REAL",                        cdp = 120 * HORA},
	{sigla = "E-AD",    nome = "EQUIPE ADMINISTRATIVA",             cdp = 132 * HORA},
	{sigla = "GEN-COR", nome = "GENERAL CORREGEDOR",                cdp = 144 * HORA},
	{sigla = "GEN-TEC", nome = "GENERAL DE TECNOLOGIA",             cdp = 156 * HORA},
	{sigla = "GEN-ADM", nome = "GENERAL ADMINISTRATIVO",            cdp = 168 * HORA},
	{sigla = "MAR-GUE", nome = "MARECHAL DE GUERRA",                cdp = 180 * HORA},
	{sigla = "MAR-EX",  nome = "MARECHAL DO EXÉRCITO",              cdp = 192 * HORA},
	{sigla = "MAR",     nome = "MARECHAL",                          cdp = 204 * HORA},
	{sigla = "GDM",     nome = "GRANDE MARECHAL",                   cdp = 216 * HORA},
	{sigla = "ADM",     nome = "ADMINISTRADOR",                     cdp = 228 * HORA},
	{sigla = "DSV",     nome = "DESENVOLVEDOR",                     cdp = 240 * HORA},
	{sigla = "SCR",     nome = "SUB CRIADOR DO EXÉRCITO BRASILEIRO", cdp = 0},
	{sigla = "CR",      nome = "CRIADOR DO EXÉRCITO BRASILEIRO",    cdp = 0},
}

-- Divisões: o nome do Team precisa COMEÇAR com [SIGLA]
C.Divisoes = {"BAC", "CIE", "BPE", "BFE"}

-- Cargos de divisão, do MENOR para o MAIOR
C.CargosDivisao = {
	{id = "CANDIDATO",    nome = "CANDIDATOS",        cdp = 0},
	{id = "PRACA",        nome = "PRAÇAS",            cdp = 0},
	{id = "GRADUADO",     nome = "GRADUADOS",         cdp = 30 * MIN},
	{id = "OFICIAL",      nome = "OFICIAIS",          cdp = 1 * HORA},
	{id = "ALTO",         nome = "ALTO ESCALÃO",      cdp = 3 * HORA},
	{id = "SUBCMT",       nome = "SUBCOMANDANTE",     cdp = 8 * HORA},
	{id = "CMT",          nome = "COMANDANTE",        cdp = 24 * HORA},
	{id = "SUPERVISOR",   nome = "SUPERVISOR",        cdp = 48 * HORA},
	{id = "SUPGERAL",     nome = "SUPERVISOR GERAL",  cdp = 72 * HORA},
	{id = "DONO",         nome = "DONOS",             cdp = 96 * HORA},
	{id = "CRIADOR",      nome = "CRIADOR",           cdp = 0},
	{id = "CRIADOR_DA",   nome = "CRIADOR DA {SIGLA}", cdp = 0},
}

-- Permissões mínimas
C.MinRecrutar = "T-SGT"
C.MinPromover = "ASP-O"
C.MinCriarTreino = "ASP-O"
C.MinDivAceitar = "OFICIAL"
C.MinDivPromover = "SUBCMT"
C.MinDivTreino = "SUBCMT"
C.TafExigePatenteDeTreino = true -- TAF também exige Aspirante+
C.WhitelistIgnoraCDP = true      -- "Setar patente" do painel whitelist ignora a CDP

-- Categorias de treino (da menor para a maior)
C.Categorias = {
	{nome = "Praças",                      patentes = {"REC", "SD", "CB"}},
	{nome = "Graduados",                   patentes = {"T-SGT", "S-SGT", "P-SGT", "SUB"}},
	{nome = "Especiais",                   patentes = {"CDT"}},
	{nome = "Oficiais subalternos",        patentes = {"ASP-O", "2-TNT", "1-TNT"}},
	{nome = "Oficiais intermediários",     patentes = {"CAP"}},
	{nome = "Oficiais superiores",         patentes = {"MAJ", "TEN-CEL", "CEL"}},
	{nome = "Oficiais generais",           patentes = {"GEN-BDA", "GEN-DIV", "GEN-EX"}},
	{nome = "Alto comando",                patentes = {"SCMT", "CMT"}},
	{nome = "Governo federal",             patentes = {"V-PRES", "PRES"}},
	{nome = "Supremacia",                  patentes = {"EM", "ES", "E-AD"}},
	{nome = "Generalato administrativo",   patentes = {"GEN-COR", "GEN-TEC", "GEN-ADM"}},
	{nome = "Marechalato",                 patentes = {"MAR-GUE", "MAR-EX", "MAR", "GDM"}},
	{nome = "Fundação",                    patentes = {"ADM", "DSV"}},
}

C.Criterios = {"Parkour", "Conduta", "Marcha", "JJs"}
C.PlaceTreino = 0          -- 0 = mesmo jogo. Ou o PlaceId de um mapa de treino
C.DuracaoBanner = 20       -- segundos do anúncio na tela
C.DuracaoAviso = 10 * 60   -- segundos que fica na aba de avisos
C.DuracaoCodigo = 3 * HORA -- validade do código do treino

-- Times (pelo começo do nome)
C.TimeEB = "EB"            -- recruta até cadete, sem divisão
C.TimeOficiais = "OF"      -- aspirante para cima, sem divisão
C.TimeCivil = "CI"         -- civis
C.MinTimeOficiais = "ASP-O"

C.MinDev = "DSV"           -- desenvolvedor para cima
C.ChamarAfetaDevs = true   -- "Chamar" também puxa desenvolvedor+

-------------------------------------------------------------------- funções (não precisa mexer)
local indice, indiceDiv = {}, {}
for i, p in ipairs(C.Patentes) do indice[p.sigla] = i end
for i, c in ipairs(C.CargosDivisao) do indiceDiv[c.id] = i end

function C.Indice(sigla) return indice[sigla] or 1 end
function C.Existe(sigla) return indice[sigla] ~= nil end
function C.Patente(sigla) return C.Patentes[C.Indice(sigla)] end
function C.Nome(sigla)
	local p = C.Patente(sigla)
	return "[" .. p.sigla .. "] " .. p.nome
end

function C.IndiceDiv(id) return indiceDiv[id] or 0 end
function C.CargoDiv(id) return C.CargosDivisao[indiceDiv[id] or 1] end
function C.NomeDiv(div, id)
	local nome = C.CargoDiv(id).nome:gsub("{SIGLA}", div)
	return "[" .. div .. "] " .. nome
end

function C.Time(prefixo)
	for _, t in ipairs(game:GetService("Teams"):GetTeams()) do
		if t.Name:sub(1, #prefixo + 2) == "[" .. prefixo .. "]" then return t end
	end
	return nil
end

function C.TimeDaPatente(sigla)
	if sigla == "CI" then return C.TimeCivil end
	if C.Indice(sigla) >= C.Indice(C.MinTimeOficiais) then return C.TimeOficiais end
	return C.TimeEB
end

function C.EhDev(sigla) return C.Indice(sigla) >= C.Indice(C.MinDev) end

function C.CategoriaDe(sigla)
	for i, cat in ipairs(C.Categorias) do
		if table.find(cat.patentes, sigla) then return i end
	end
	return nil
end

return C
