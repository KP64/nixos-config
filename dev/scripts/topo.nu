# Generates and if possible displays the network topology created by nix-topology
@example "Build topology" {topo}
@example $"Show (ansi yellow)main(ansi reset) topology" {topo main}
@example $"Show (ansi yellow)network(ansi reset) topology" {topo network}
def main [topology_type?: string]: nothing -> nothing {
    rom build $".#topology.($env.SYSTEM).config.output" -- --accept-flake-config

    if $topology_type == null {
        return
    }

    let topology_types: list<string> = glob result/*.svg | each { path parse | get stem }
    if $topology_type not-in $topology_types {
        $topology_types
        | each { $"(ansi yellow)($in)(ansi reset)" }
        | str join " or "
        | error make --unspanned $"No such topology. Should be either ($in)"
    }
    kitten icat result/($topology_type).svg
}
