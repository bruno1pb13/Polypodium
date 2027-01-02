# Toxicidade das plantas comuns

De onde vem o campo `petToxicity` (cães e gatos) de cada planta de
`assets/data/starter_species.json`. Conferido em 2027-01-02. Este arquivo não
vai no app.

Regras:

- "não tóxica" só quando uma fonte confirma para animais de estimação;
- "tóxica" quando uma fonte diz isso, mesmo que o efeito seja leve ou só um dos
  dois animais seja afetado;
- sem fonte que trate de animais de estimação, o campo fica vazio e o app não
  afirma nada. Listas de toxicidade só para pessoas não contam.

"Gênero" na observação: a fonte trata o gênero inteiro, não a espécie. "Com
outro nome": a fonte usa um sinônimo ou uma grafia antiga da mesma espécie.

Ao mudar o valor no JSON, mude a linha aqui: `starter_species_test.dart`
confere se os dois batem.

| Planta | Cães e gatos | Fonte | Observação |
|---|---|---|---|
| Epipremnum aureum | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/devils-ivy) |  |
| Dracaena trifasciata | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/golden-birds-nest) |  |
| Dracaena angolensis | tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/dracaena-angolensis/), [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/dracaena) |  |
| Spathiphyllum wallisii | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/peace-lily) | gênero |
| Monstera deliciosa | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/ceriman) |  |
| Monstera adansonii | tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/monstera-adansonii/) |  |
| Zamioculcas zamiifolia | tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/zamioculcas-zamiifolia/) |  |
| Philodendron hederaceum | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/heartleaf-philodendron) |  |
| Thaumatophyllum bipinnatifidum | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/lacy-tree-philodendron) |  |
| Philodendron erubescens | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/philodendron-pertusum) | gênero |
| Dieffenbachia seguine | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/charming-dieffenbachia) | gênero |
| Aglaonema commutatum | tóxica | [Merck Veterinary Manual](https://www.merckvetmanual.com/toxicology/poisonous-plants/houseplants-and-ornamentals-toxic-to-animals) |  |
| Anthurium andraeanum | tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/anthurium-andraeanum/), [Merck Veterinary Manual](https://www.merckvetmanual.com/toxicology/poisonous-plants/houseplants-and-ornamentals-toxic-to-animals) |  |
| Alocasia macrorrhizos | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/alocasia) | gênero |
| Alocasia sanderiana | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/alocasia) | gênero |
| Colocasia esculenta | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/elephant-ears-colocasia-esculenta) |  |
| Caladium bicolor | tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/caladium-bicolor/), [Merck Veterinary Manual](https://www.merckvetmanual.com/toxicology/poisonous-plants/houseplants-and-ornamentals-toxic-to-animals) |  |
| Syngonium podophyllum | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/arrow-head-vine) |  |
| Zantedeschia aethiopica | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/arum-lily) |  |
| Chlorophytum comosum | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/spider-plant), [ASPCA](https://www.aspca.org/node/68748) | o Merck descreve vômito e salivação em gatos que a comem |
| Nephrolepis exaltata | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/feather-palm) |  |
| Adiantum raddianum | — | — |  |
| Asplenium nidus | não tóxica | [UF/IFAS Extension](https://blogs.ifas.ufl.edu/osceolaco/2023/05/23/great-plants-for-the-office/) |  |
| Platycerium bifurcatum | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/common-staghorn-fern) |  |
| Goeppertia orbifolia | não tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/goeppertia-orbifolia/) |  |
| Goeppertia makoyana | não tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/goeppertia-makoyana/) |  |
| Goeppertia zebrina | não tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/goeppertia-zebrina/) |  |
| Goeppertia insignis | não tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/goeppertia-insignis/) |  |
| Maranta leuconeura | não tóxica | [UF/IFAS Extension](https://blogs.ifas.ufl.edu/osceolaco/2023/05/23/great-plants-for-the-office/) |  |
| Ctenanthe oppenheimiana | — | — |  |
| Stromanthe thalia | — | — |  |
| Peperomia obtusifolia | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/american-rubber-plant) |  |
| Peperomia argyreia | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/watermelon-begonia) |  |
| Peperomia caperata | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/emerald-ripple-peperomia) |  |
| Pilea peperomioides | não tóxica | [ASPCA](https://www.aspca.org/news/are-succulents-safe-have-around-pets), [NC State Extension](https://plants.ces.ncsu.edu/plants/pilea-peperomioides/) |  |
| Pilea cadierei | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/aluminum-plant) | com outro nome |
| Fittonia albivenis | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/nerve-plant) | com outro nome |
| Hypoestes phyllostachya | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/babys-tears) |  |
| Ficus lyrata | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/weeping-fig) | gênero |
| Ficus elastica | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/weeping-fig) | gênero |
| Ficus benjamina | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/fig) |  |
| Dracaena fragrans | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/corn-plant) |  |
| Dracaena marginata | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/madagascar-dragon-tree) |  |
| Dracaena sanderiana | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/corn-plant) | gênero |
| Cordyline fruticosa | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/baby-doll-ti-plant) | com outro nome |
| Chamaedorea elegans | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/bamboo-palm) |  |
| Dypsis lutescens | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/areca-palm) |  |
| Howea forsteriana | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/forster-sentry-palm) |  |
| Rhapis excelsa | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/fan-tufted-palm) | com outro nome |
| Phoenix roebelenii | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/miniature-date-palm) | com outro nome |
| Cycas revoluta | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/sago-palm) |  |
| Beaucarnea recurvata | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/bottle-palm) |  |
| Pachira aquatica | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/money-tree) |  |
| Schefflera arboricola | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/octopus-tree) | gênero |
| Aspidistra elatior | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/cast-iron-plant) |  |
| Codiaeum variegatum | tóxica | [Pet Poison Helpline](https://www.petpoisonhelpline.com/poison/croton/) | leve |
| Polyscias fruticosa | tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/polyscias-fruticosa/) |  |
| Hedera helix | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/branching-ivy) |  |
| Tradescantia zebrina | tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/tradescantia-zebrina/) |  |
| Tradescantia spathacea | tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/tradescantia-spathacea/) |  |
| Tradescantia pallida | tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/tradescantia-pallida/) |  |
| Callisia repens | tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/callisia-repens/) |  |
| Plectranthus verticillatus | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/swedish-ivy) | com outro nome |
| Coleus scutellarioides | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/coleus) | listada pelo nome popular, com outra espécie do gênero |
| Gynura aurantiaca | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/purple-passion-vine) | com outro nome |
| Asparagus setaceus | tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/asparagus-setaceus/) |  |
| Asparagus densiflorus | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/asparagus-fern) |  |
| Hoya carnosa | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/hindu-rope-plant) |  |
| Aloe vera | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/aloe) |  |
| Crassula ovata | tóxica | [ASPCA](https://www.aspca.org/news/are-succulents-safe-have-around-pets) |  |
| Echeveria elegans | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/chickens-and-hens) |  |
| Sempervivum tectorum | não tóxica | [ASPCA](https://www.aspca.org/node/68748) |  |
| Haworthiopsis attenuata | não tóxica | [ASPCA](https://www.aspca.org/node/68748), [NC State Extension](https://plants.ces.ncsu.edu/plants/haworthiopsis-attenuata/) |  |
| Gasteria carinata | — | — |  |
| Sedum morganianum | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/burros-tail) |  |
| Graptopetalum paraguayense | não tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/graptopetalum-paraguayense/) |  |
| Kalanchoe blossfeldiana | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/kalanchoe) | gênero |
| Kalanchoe daigremontiana | tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/kalanchoe-daigremontiana/) |  |
| Curio rowleyanus | tóxica | [ASPCA](https://www.aspca.org/news/are-succulents-safe-have-around-pets) |  |
| Portulacaria afra | — | — |  |
| Adenium obesum | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/desert-azalea) |  |
| Euphorbia milii | tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/euphorbia-milii/) |  |
| Euphorbia tirucalli | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/pencil-cactus) |  |
| Euphorbia pulcherrima | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/poinsettia) |  |
| Schlumbergera truncata | não tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/schlumbergera-truncata/) |  |
| Echinocactus grusonii | — | — |  |
| Mammillaria elongata | não tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/mammillaria/) | gênero; os espinhos ferem |
| Opuntia microdasys | não tóxica | [ASPCA](https://www.aspca.org/news/are-succulents-safe-have-around-pets), [NC State Extension](https://plants.ces.ncsu.edu/plants/opuntia-microdasys/) | os espinhos ferem |
| Cereus jamacaru | — | — |  |
| Epiphyllum oxypetalum | — | — |  |
| Phalaenopsis amabilis | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/phalaenopsis-orchid) | gênero |
| Dendrobium nobile | não tóxica | [ASPCA](https://www.aspca.org/node/68748) | orquídeas em geral |
| Cattleya labiata | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/cattleya-labiata) |  |
| Guzmania lingulata | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/orange-star) |  |
| Aechmea fasciata | não tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/aechmea-fasciata/) |  |
| Tillandsia usneoides | não tóxica | [UF/IFAS Extension](https://blogs.ifas.ufl.edu/osceolaco/2023/05/23/great-plants-for-the-office/) | gênero |
| Streptocarpus ionanthus | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/african-violet) | gênero |
| Begonia rex | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/peace-begonia) |  |
| Begonia maculata | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/begonia) | gênero |
| Begonia cucullata | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/pink-pearl) |  |
| Cyclamen persicum | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/cyclamen) | gênero |
| Impatiens walleriana | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/buzzy-lizzie) | gênero |
| Pelargonium zonale | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/geranium) | gênero |
| Hydrangea macrophylla | tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/hydrangea-macrophylla/) |  |
| Rhododendron simsii | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/azalea) | gênero |
| Camellia japonica | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/camellia) |  |
| Gardenia jasminoides | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/cape-jasmine) |  |
| Jasminum polyanthum | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/jasmine) | gênero |
| Hibiscus rosa-sinensis | — | — |  |
| Bougainvillea spectabilis | — | — |  |
| Lantana camara | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/lantana) |  |
| Nerium oleander | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/oleander) |  |
| Ixora coccinea | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/flame-woods) |  |
| Strelitzia reginae | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/bird-paradise-flower) |  |
| Plumeria rubra | — | — |  |
| Clivia miniata | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/clivia-lily) | gênero |
| Hippeastrum hybridum | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/barbados-lily) | gênero |
| Lilium longiflorum | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/easter-lily) | tóxico para gatos |
| Agapanthus africanus | tóxica | [Merck Veterinary Manual](https://www.merckvetmanual.com/toxicology/poisonous-plants/houseplants-and-ornamentals-toxic-to-animals) |  |
| Chrysanthemum morifolium | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/chrysanthemum) | gênero |
| Gerbera jamesonii | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/african-daisy) |  |
| Petunia hybrida | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/petunia) | gênero |
| Helianthus annuus | não tóxica | [ASPCA](https://www.aspca.org/node/68748) | gênero |
| Zinnia elegans | não tóxica | [ASPCA](https://www.aspca.org/node/68748) |  |
| Tagetes patula | tóxica | [Pet Poison Helpline](https://www.petpoisonhelpline.com/poison/marigold/) | leve; gênero |
| Portulaca grandiflora | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/moss-rose) | listada pelo nome popular, com outra espécie do gênero |
| Dianthus caryophyllus | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/carnation) |  |
| Rosa chinensis | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/rose) | gênero |
| Lavandula dentata | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/lavender) | listada pelo nome popular, com outra espécie do gênero |
| Dionaea muscipula | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/venus-fly-trap) |  |
| Ocimum basilicum | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/basil) |  |
| Petroselinum crispum | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/parsley) |  |
| Allium schoenoprasum | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/chives) |  |
| Allium fistulosum | tóxica | [Merck Veterinary Manual](https://www.merckvetmanual.com/toxicology/food-hazards/allium-spp-toxicosis-in-animals) | gênero |
| Coriandrum sativum | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/cilantro) |  |
| Mentha spicata | tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/mentha-spicata/) |  |
| Salvia rosmarinus | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/rosemary) |  |
| Origanum vulgare | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/oregano) |  |
| Thymus vulgaris | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/thyme) |  |
| Salvia officinalis | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/sage) |  |
| Melissa officinalis | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/lemon-balm) |  |
| Cymbopogon citratus | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/lemon-grass) |  |
| Laurus nobilis | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/bay-laurel) |  |
| Solanum lycopersicum | tóxica | [NC State Extension](https://plants.ces.ncsu.edu/plants/solanum-lycopersicum/), [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/tomato-plant) |  |
| Capsicum annuum | tóxica | [Merck Veterinary Manual](https://www.merckvetmanual.com/toxicology/poisonous-plants/houseplants-and-ornamentals-toxic-to-animals) |  |
| Lactuca sativa | — | — |  |
| Eruca vesicaria | — | — |  |
| Brassica oleracea | — | — |  |
| Cucumis sativus | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/cucumber) |  |
| Daucus carota | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/carrot-flower) |  |
| Fragaria ananassa | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/strawberry) | gênero |
| Citrus limon | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/lemon) |  |
| Citrus sinensis | tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/orange) |  |
| Plinia cauliflora | — | — |  |
| Persea americana | tóxica | [Merck Veterinary Manual](https://www.merckvetmanual.com/toxicology/food-hazards/avocado-persea-spp-toxicosis-in-animals) | cães resistem mais; aves, muito menos |
| Musa acuminata | não tóxica | [ASPCA](https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/banana) |  |
| Malpighia emarginata | — | — |  |

## Pendentes

Com fonte: 141 de 157. Sem fonte confiável até agora, com o campo vazio (16): *Adiantum raddianum*, *Ctenanthe oppenheimiana*, *Stromanthe thalia*, *Gasteria carinata*, *Portulacaria afra*, *Echinocactus grusonii*, *Cereus jamacaru*, *Epiphyllum oxypetalum*, *Hibiscus rosa-sinensis*, *Bougainvillea spectabilis*, *Plumeria rubra*, *Lactuca sativa*, *Eruca vesicaria*, *Brassica oleracea*, *Plinia cauliflora*, *Malpighia emarginata*.

Nenhuma delas aparece na lista da ASPCA; o que se acha sobre elas é de blogs e
lojas, de listas só para pessoas ou trata de outra espécie do gênero.

Pendente também: os intervalos de rega são pontos de partida revisados por
coerência, sem uma fonte por planta.
